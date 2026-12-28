# title: Your own Game Boy, GBA and DS games
# who: agent
# The Games page: plays the games you put in the "games" folder of the shared drive, in the browser, and keeps
# each player's saves on the server. No games are included. Downloads EmulatorJS 4.2.3 (free, GPL-3.0) and checks every file.
wanted(){ on GAMES; }
E=/opt/apps/goto/site/games/ejs
finished(){ active home-games && [ "$(code /api/games/health)" = 200 ] && [ "$(code /games/ejs/loader.js)" = 200 ] && (cd $E && sha256sum -c --quiet "$KIT/lib/emulator.sha256") >/dev/null 2>&1; }
perform(){
  apt_get python3-pil curl; local h f n; install -d $E
  while read -r h f; do
    echo "$h  $E/$f" | sha256sum -c --quiet >/dev/null 2>&1 && continue
    n=$(mktemp); curl -sfL -m 120 -o "$n" "https://cdn.emulatorjs.org/4.2.3/data/$f" || { rm -f "$n"; stop "Could not download the emulator file $f"; }
    echo "$h  $n" | sha256sum -c --quiet >/dev/null 2>&1 || { rm -f "$n"; stop "The emulator file $f is not the expected one, so it was not used"; }
    install -D -m 644 "$n" "$E/$f"; rm -f "$n"
  done < "$KIT/lib/emulator.sha256"
  [ -d /srv/data ] || stop "First the file sharing: sudo ./install.sh run files"
  [ -d /srv/data/games ] || install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" /srv/data/games
  put usr/local/sbin/home-games 755; put etc/systemd/system/home-games.service
  systemctl daemon-reload; systemctl enable -q home-games; systemctl restart home-games; put opt/apps/goto/Caddyfile
  compose goto up -d --force-recreate; wait_for "The Games page" 30 finished
}
