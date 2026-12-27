# title: Jellyfin, for films, shows and photos
# who: agent
# Also stops Uptime Kuma and Speedtest Tracker, which earlier versions of the kit used. Their folders stay.
wanted(){ :; }
finished(){ up jellyfin && ! up uptime-kuma && ! up speedtest-tracker && curl -s -m 5 http://127.0.0.1:8096/health | grep -q Healthy; }
perform(){
  install -d -m 700 /opt/apps/jellyfin
  install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" /opt/apps/jellyfin/{config,config/config,cache}
  [ -f /opt/apps/jellyfin/config/config/network.xml ] || { put opt/apps/jellyfin/config/config/network.xml; chown "$(get OWNER_UID):$(get OWNER_GID)" /opt/apps/jellyfin/config/config/network.xml; }
  put opt/apps/jellyfin/compose.yaml; say "starting Jellyfin (the first time downloads it)"; compose jellyfin up -d
  local a; for a in uptime-kuma speedtest; do [ -f /opt/apps/$a/compose.yaml ] || continue; compose $a down; mv /opt/apps/$a/compose.yaml /opt/apps/$a/compose.yaml.old; say "stopped $a, no longer part of the kit. Its data is still in /opt/apps/$a"; done
  wait_for "Jellyfin" 90 finished
}
