# title: Accounts in the apps, and your router's DNS
# who: person
# In the browser: Jellyfin's first start, Uptime Kuma's account and monitors, and your router's DNS.
# docs/guide.md, part 5, has each one. Afterwards run this step, which asks for Uptime Kuma's
# backup link and notes that you are finished.
wanted(){ :; }
finished(){ [ -f "$STATE/accounts-done" ]; }
perform(){
  [ -t 0 ] || person "Follow docs/guide.md, part 5, then run this yourself: sudo ./install.sh run accounts"
  local u t a
  curl -s -m 5 http://127.0.0.1:8096/System/Info/Public | grep -q '"StartupWizardCompleted":true' || stop "Jellyfin's first start isn't finished: open http://$(get LAN_IP):8096 before the firewall, or https://$(get TS_HOST)/movies/"
  if on DATA_DRIVE; then read -rp "  Paste the Push URL of the Backups monitor from Uptime Kuma: " u; t=$(sed -nE 's#.*/api/push/([A-Za-z0-9]+).*#\1#p' <<<"$u"); [ -n "$t" ] || stop "That is not a push link"
    ( umask 077; echo "$t" > /etc/backup-system.token ); fi
  read -rp "  Does your router hand out $(get LAN_IP) as the DNS server? (yes/no) " a; [ "$a" = yes ] || stop "Do that first, so your devices use the ad blocker"
  touch "$STATE/accounts-done"
}
