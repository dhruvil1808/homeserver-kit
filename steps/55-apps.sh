# title: Jellyfin, Uptime Kuma and Speedtest Tracker
# who: agent
# Films and photos, monitoring, and a speed test every 6 hours.
wanted(){ :; }
finished(){ up jellyfin && up uptime-kuma && up speedtest-tracker && curl -s -m 5 http://127.0.0.1:8096/health | grep -q Healthy && curl -s -m 5 -o /dev/null http://127.0.0.1:3001/ && curl -sf -m 5 -o /dev/null http://127.0.0.1:8765/api/healthcheck; }
perform(){
  [ -s /opt/apps/speedtest/.env ] || person "First the passwords: sudo ./install.sh run passwords"
  install -d -m 700 /opt/apps/jellyfin /opt/apps/uptime-kuma /opt/apps/speedtest
  install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" /opt/apps/jellyfin/{config,config/config,cache}
  [ -f /opt/apps/jellyfin/config/config/network.xml ] || { put opt/apps/jellyfin/config/config/network.xml; chown "$(get OWNER_UID):$(get OWNER_GID)" /opt/apps/jellyfin/config/config/network.xml; }
  local a; for a in jellyfin uptime-kuma speedtest; do put opt/apps/$a/compose.yaml; say "starting $a (the first time downloads it)"; compose $a up -d; done
  wait_for "Speedtest" 60 test -f /opt/apps/speedtest/config/nginx/site-confs/default.conf
  CHANGED=; kit put opt/apps/speedtest/default.conf 600 >/dev/null || exit 1
  cmp -s /opt/apps/speedtest/default.conf /opt/apps/speedtest/config/nginx/site-confs/default.conf || { cat /opt/apps/speedtest/default.conf > /opt/apps/speedtest/config/nginx/site-confs/default.conf; compose speedtest restart; }
  wait_for "The apps" 90 finished
}
