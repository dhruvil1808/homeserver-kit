# title: The home page and its services
# who: agent
# Installs the pages, the small programs behind them and Caddy, the front door for everything.
wanted(){ :; }
S="home-system home-extras home-map"
finished(){ local s; for s in $S; do active "$s" || return 1; done; up goto && [ "$(code /home)" = 200 ] && [ "$(code /up/movies)" = 200 ]; }
perform(){
  [ -s /var/lib/home-system/password.json ] || person "First the passwords: sudo ./install.sh run passwords"
  [ -s /etc/goto-cert/cert.pem ] || person "First Tailscale: sudo ./install.sh run tailscale"
  getent passwd homemap >/dev/null || useradd --system --user-group --shell /usr/sbin/nologin homemap
  kit map | grep -q changed && CHANGED=1
  local f s; for s in $S; do put usr/local/sbin/$s 755; put etc/systemd/system/$s.service; done
  put usr/local/sbin/home-readings 755; put etc/systemd/system/home-readings.service; put etc/systemd/system/home-readings.timer
  (cd files/opt/apps/goto/site && find . -type f) | sed 's#^\./##' | while read -r f; do kit put "opt/apps/goto/site/$f" 644 >/dev/null || exit 1; done || exit 1
  put opt/apps/goto/compose.yaml; put opt/apps/goto/Caddyfile
  systemctl daemon-reload; systemctl enable -q $S home-readings.timer; systemctl restart $S; systemctl start home-readings.timer home-readings.service
  docker run --rm -v /opt/apps/goto/Caddyfile:/c:ro -v /etc/goto-cert:/certs:ro caddy:2-alpine caddy validate --adapter caddyfile --config /c >/var/log/homeserver-kit-docker.log 2>&1 || stop "The Caddyfile is not valid, see /var/log/homeserver-kit-docker.log"
  compose goto up -d --force-recreate; wait_for "The home page" 40 finished
}
