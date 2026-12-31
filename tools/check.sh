#!/bin/bash
# Tests the finished server from the inside. Changes nothing. Run it with: sudo ./install.sh check
cd "$(dirname "$0")/.." || exit 1; . lib/common.sh; bad=0
t(){ if [ "$2" = "$3" ]; then printf '  ok    %s\n' "$1"; else printf '  WRONG %s: expected %s, got %s\n' "$1" "$3" "${2:-nothing}"; bad=1; fi; }
ip=$(get LAN_IP) ts=$(get TS_IP) host=$(get TS_HOST)
page(){ curl -sL -m 15 -o /dev/null -w '%{http_code}' --resolve "$host:443:$ip" "https://$host$1"; }
echo "Pages, over https"; for x in home system network uptime board music movies/web/ adblocker/login.html; do t "/$x" "$(page "/$x")" 200; done
t "certificate is trusted" "$(curl -s -o /dev/null -w '%{ssl_verify_result}' --resolve "$host:443:$ip" "https://$host/home")" 0
if on SPEED; then t "/speedtest" "$(page /speedtest)" 200; t "speed test" "$(page /up/speed)" 200; fi
if on CAMERA; then t "camera refuses without the password" "$(page /cam/stream.html)" 401; fi
t "/passwords" "$(page /passwords)" 200
if on PRINTER; then t "/print" "$(page /print)" 200; fi
if on GAMES; then t "/games" "$(page /games)" 200; fi
if on SITES; then t "websites on port 9000" "$(curl -s -m 10 -o /dev/null -w '%{http_code}' --resolve "$host:9000:$ip" "https://$host:9000/")" 200; t "the websites app can not reach the home pages" "$(docker exec sites wget -q -T 4 -O /dev/null "http://$ip/home" >/dev/null 2>&1 && echo reached || echo refused)" refused; t "a website can not ask the home pages anything" "$(curl -s -m 10 -o /dev/null -w '%{http_code}' -H "Origin: https://$host:9000" --resolve "$host:443:$ip" "https://$host/api/extras/board")" 403; fi
if on VPN; then t "/vpn" "$(page /vpn)" 200; fi
echo "Changes need the password"
t "restart without the password" "$(curl -s -m 10 -o /dev/null -w '%{http_code}' -X POST -H 'X-Home: 1' -H 'Content-Type: application/json' -d '{}' --resolve "$host:443:$ip" "https://$host/api/system/check-password")" 401
t "request from another website" "$(curl -s -m 10 -o /dev/null -w '%{http_code}' -X POST -d '{}' --resolve "$host:443:$ip" "https://$host/api/system/check-password")" 403
t "a saved password can not be replaced without the System password" "$(curl -s -m 10 -o /dev/null -w '%{http_code}' -X POST -H 'X-Home: 1' -H 'Content-Type: application/json' -d '{"what":"files","new":"not-a-real-one"}' --resolve "$host:443:$ip" "https://$host/api/passwords/change")" 400
t "the log without the password" "$(page /api/logs/log)" 401
echo "Ad blocker"; q(){ python3 -I - "$ip" "$1" <<'P'
import socket,struct,sys
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM); s.settimeout(5); s.sendto(struct.pack(">6H",7,256,1,0,0,0)+b"".join(bytes([len(x)])+x.encode() for x in sys.argv[2].split("."))+b"\0\0\1\0\1",(sys.argv[1],53))
try: r=s.recv(1500); print(".".join(map(str,r[-4:])) if r[7] else "no answer")
except OSError: print("no reply")
P
}; t "ads are blocked" "$(q doubleclick.net)" 0.0.0.0; t "goto leads here" "$(q goto)" "$ip"; [[ $(q example.com) =~ ^[0-9.]+$ ]]; t "other sites work" $? 0
echo "Safety"; t "safe mode is ready" "$(nft -c -f /etc/homesafe.nft >/dev/null 2>&1; echo $?)" 0; t "safe mode is off" "$(systemctl is-active homesafe)" inactive; t "firewall" "$(systemctl is-active homefw)" active; t "SSH passwords are off" "$(sshd -T | awk '$1=="passwordauthentication"{print $2}')" no
t "firewall lets your home network in" "$(nft list chain inet homefw forward | grep -cF "ip saddr $(get LAN_NET) meta l4proto tcp")" 1
t "Jellyfin is locked in" "$(docker inspect -f '{{.HostConfig.ReadonlyRootfs}} {{.HostConfig.CapDrop}} {{.HostConfig.SecurityOpt}}' jellyfin)" "true [ALL] [no-new-privileges:true]"
for c in jellyfin; do t "$c can't pose as the server's screen" "$(docker exec $c curl -s -m 4 -o /dev/null -w '%{http_code}' "http://$ip/home")" 000; done
if on DATA_DRIVE; then t "data drive" "$(findmnt -n -o OPTIONS /srv/data | grep -o '^rw')" rw; t "backup" "$(python3 -Ic 'import json;print(json.load(open("/opt/apps/goto/site/backup.json"))["ok"])' 2>/dev/null)" True; fi
t "Monitors page is up to date" "$(python3 -Ic 'import json,time;print(time.time()-json.load(open("/opt/apps/goto/site/uptime.json"))["seen"]<300)' 2>/dev/null)" True
if on TELEGRAM; then for s in home-notify home-watch; do t "$s" "$(systemctl is-active $s)" active; done; fi
if on ASSISTANT && on TELEGRAM; then t "assistant" "$(systemctl is-active home-ask)" active; t "assistant without a command line" "$(python3 -Ic 'import tomllib;print(tomllib.load(open("/etc/home-codex/config.toml","rb"))["features"]["shell_tool"])')" False; fi
t "failed services" "$(systemctl --failed --type=service,mount,timer --no-legend --plain | awk '{print $1}' | tr '\n' ' ')" ""
[ $bad = 0 ] && echo "Everything works" || { echo "Some checks failed. docs/troubleshooting.md has the usual causes"; exit 1; }
