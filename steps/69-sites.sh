# title: Websites of your own
# who: agent
# Every folder in "websites" in the shared folder is a website, on port 9000, for the home network and Tailscale only.
# goto/sites lists them. Only plain pages: no programs run there. The app can't change anything or start a connection.
wanted(){ on SITES; }
finished(){ [ "$(docker inspect -f '{{.State.Health.Status}}' sites 2>/dev/null)" = healthy ] && grep -q ':9000/ 302' /opt/apps/goto/Caddyfile; }
perform(){
  [ -s /etc/goto-cert/cert.pem ] || person "First Tailscale: sudo ./install.sh run tailscale"
  [ -d /srv/data ] || stop "First: sudo ./install.sh run files"
  if on DATA_DRIVE; then findmnt /srv/data >/dev/null || stop "The data drive is not available"; fi
  install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" /srv/data/websites
  install -d -m 700 /opt/apps/sites; local f; for f in compose.yaml Caddyfile list.html missing.html; do put opt/apps/sites/$f; done
  compose sites up -d --force-recreate
  put opt/apps/goto/Caddyfile; compose goto up -d --force-recreate; put usr/local/sbin/home-uptime 755
  if [ -f "$STATE/firewall-kept" ]; then put etc/homefw.nft; nft -c -f /etc/homefw.nft || stop "The firewall's rules are not valid"; systemctl restart homefw; systemctl start homefw-ipv6; fi
  wait_for "The websites app" 60 finished
}
