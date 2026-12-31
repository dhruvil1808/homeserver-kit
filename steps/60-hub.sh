# title: The home page and its services
# who: agent
# Also safe mode (off until you turn it on) and the Monitors page with uptime, faults and logs; system and app logs are kept for 7 days.
# Installs the pages, the small programs behind them and Caddy, the front door for everything.
wanted(){ :; }
S="home-system home-extras home-map home-logs home-music home-passwords"
finished(){ local s; for s in $S; do active "$s" || return 1; done; up goto && [ "$(code /home)" = 200 ] && [ "$(code /api/logs/faults)" = 200 ] && [ "$(code /up/movies)" = 200 ] && [ "$(code /uptime)" = 200 ] && [ "$(code /api/passwords/health)" = 200 ]; }
perform(){
  [ -s /var/lib/home-system/password.json ] || person "First the passwords: sudo ./install.sh run passwords"
  [ -s /etc/goto-cert/cert.pem ] || person "First Tailscale: sudo ./install.sh run tailscale"
  getent passwd homemap >/dev/null || useradd --system --user-group --shell /usr/sbin/nologin homemap
  kit map | grep -q changed && CHANGED=1
  apt_get python3-mutagen python3-pil   # names and covers inside the music files
  local f s; for s in $S; do put usr/local/sbin/$s 755; put etc/systemd/system/$s.service; done
  put usr/local/sbin/home-readings 755; put etc/systemd/system/home-readings.service; put etc/systemd/system/home-readings.timer
  (cd files/opt/apps/goto/site && find . -type f) | sed 's#^\./##' | while read -r f; do kit put "opt/apps/goto/site/$f" 644 >/dev/null || exit 1; done || exit 1
  rm -f /opt/apps/goto/site/{anek.ttf,console.css,kuma.html,logs.html} /opt/apps/goto/site/net3d-*.webp   # from earlier versions of the kit
  on PRINTER || systemctl disable -q --now home-print 2>/dev/null; on GAMES || systemctl disable -q --now home-games 2>/dev/null
  on DECOS || systemctl disable -q --now home-decos 2>/dev/null; on ROUTER_READ || systemctl disable -q --now home-router 2>/dev/null
  on ASSISTANT || systemctl disable -q --now home-ask home-codex 2>/dev/null; if ! on SITES && up sites; then compose sites down; say "stopped the websites; their folder stays"; fi
  on SPEED || { systemctl disable -q --now home-speed 2>/dev/null; rm -f /opt/apps/goto/site/speed.json; }
  put etc/homesafe.nft; put etc/systemd/system/homesafe.service; put usr/local/sbin/homefw-ipv6 755; nft -c -f /etc/homesafe.nft || stop "The rules for safe mode are not valid"
  CHANGED=; put etc/systemd/journald.conf.d/keep.conf; [ -z "$CHANGED" ] || systemctl restart systemd-journald
  put opt/apps/goto/compose.yaml; put opt/apps/goto/Caddyfile
  systemctl daemon-reload; systemctl enable -q $S home-readings.timer; systemctl restart $S; systemctl start home-readings.timer home-readings.service
  docker run --rm -v /opt/apps/goto/Caddyfile:/c:ro -v /etc/goto-cert:/certs:ro caddy:2-alpine caddy validate --adapter caddyfile --config /c >/var/log/homeserver-kit-docker.log 2>&1 || stop "The Caddyfile is not valid, see /var/log/homeserver-kit-docker.log"
  compose goto up -d --force-recreate; wait_for "The home page" 40 finished
}
