#!/bin/bash
# Removes the kit's programs and settings. Keeps /srv/data, /opt/apps, Docker and Tailscale.
[ "$EUID" = 0 ] || { echo "Run it with sudo"; exit 1; }
echo "First set your router's DNS back to automatic, or websites stop loading at home."
read -rp "Type remove to go on: " a; [ "$a" = remove ] || exit 1
for d in /opt/apps/*/; do (cd "$d" && docker compose down 2>/dev/null); done
for t in backup-system update-apps renew-goto-cert homefw-ipv6 home-readings home-uptime home-health restart-if-needed; do systemctl disable -q --now $t.timer 2>/dev/null; systemctl stop $t.service 2>/dev/null; done   # also a job that is running now
systemctl stop "home-fix@*" 2>/dev/null
systemctl disable -q --now home-touch.path 2>/dev/null
for s in homesafe home-ask home-codex home-notify home-watch restart-check home-speed home-logs home-music home-passwords home-print home-games home-decos home-router home-net home-lid home-display home-fold home-touch home-system home-cam home-vpn home-extras home-map home-diag camera-secrets homefw AdGuardHome; do systemctl disable -q --now $s 2>/dev/null; done
cd "$(dirname "$0")/../files" || exit 1
find usr/local etc/systemd/system -maxdepth 4 -type f ! -path '*data.conf' ! -name media-drive-retry.service ! -name wait-for-quiet-tpm ! -name steady.conf | while read -r f; do rm -f "/$f"; done
[ -f /etc/dhcpcd.conf ] && sed -i '/^# homeserver-kit: start/,/^# homeserver-kit: end/d' /etc/dhcpcd.conf
rm -rf /usr/local/lib/ookla /var/lib/home-music /var/lib/home-notify   # Ookla's program, and the key of your Telegram bot
rm -rf /usr/local/lib/home-codex /etc/home-codex /var/lib/home-codex /var/lib/home-ask /etc/sysctl.d/60-hardening.conf   # the assistant and its ChatGPT sign-in
rm -rf /etc/deco-password.cred /etc/router-password.cred /etc/home-decos.json /etc/home-router.json /etc/home-print.json /var/cache/home-print
rm -rf /etc/systemd/system/home-readings.timer.d; rm -f /etc/homefw.nft /etc/homesafe.nft /etc/systemd/journald.conf.d/keep.conf /etc/home-map.json /etc/network/interfaces.d/lan /etc/systemd/logind.conf.d/lid.conf /etc/udev/rules.d/90-touch-follows-screen.rules /etc/chromium/policies/managed/homescreen.json /etc/systemd/system/AdGuardHome.service /etc/systemd/resolved.conf.d/homeserver-kit.conf
[ -f /etc/samba/smb.conf.before-kit ] && mv /etc/samba/smb.conf.before-kit /etc/samba/smb.conf && systemctl restart smbd
umount /run/camera-secrets 2>/dev/null; rm -rf /run/camera-secrets   # the camera's password, opened in memory
rm -f /etc/homeserver-kit/firewall-kept   # so a new firewall undoes itself again unless confirmed
systemctl daemon-reload; systemctl reset-failed "home-*" 2>/dev/null; systemctl restart systemd-journald; systemctl restart systemd-resolved 2>/dev/null
echo "Removed. SSH still accepts keys only. Kept, delete them yourself if you want:"
echo "  /opt/apps  /opt/AdGuardHome  /etc/homeserver-kit  /var/lib/home-system  /var/lib/home-extras  /var/lib/home-speed  /var/lib/home-uptime  /var/lib/home-games (saves)  /srv/data (your files and backups)"
[ -d /etc/network/interfaces.d ] && echo "If you used the cable with Wi-Fi backup, restart the computer now."
exit 0
