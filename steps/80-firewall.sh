# title: Firewall
# who: agent
# Refuses everything that isn't on the list. It undoes itself after 3 minutes unless you confirm
# from a NEW connection with: sudo ./install.sh keep-firewall   So a mistake can't lock you out.
wanted(){ :; }
finished(){ active homefw && [ -f "$STATE/firewall-kept" ] && systemctl is-active -q homefw-ipv6.timer; }
perform(){
  put etc/homefw.nft; put usr/local/sbin/homefw-ipv6 755; local f; for f in homefw.service homefw-ipv6.service homefw-ipv6.timer; do put etc/systemd/system/$f; done
  nft -c -f /etc/homefw.nft || stop "The rules are not valid, nothing changed"
  active ufw && stop "ufw is running and would clash. Turn it off first"
  systemctl daemon-reload; systemctl stop homefw-undo.timer 2>/dev/null; systemctl reset-failed homefw-undo.service 2>/dev/null
  systemd-run --quiet --unit=homefw-undo --on-active=180 --timer-property=AccuracySec=1s /usr/bin/systemctl stop homefw homefw-ipv6.timer
  systemctl restart homefw || stop "The firewall did not start"; systemctl start homefw-ipv6.timer
  [ -f "$STATE/firewall-kept" ] && { systemctl stop homefw-undo.timer; return; }
  person "The firewall is on for 3 minutes. Open a NEW connection to the server and run there: sudo ./install.sh keep-firewall   If you can't connect, wait: it turns itself off"
}
