# title: Accounts in the apps, and your router's DNS
# who: person
# In the browser: Jellyfin's first start and your router's DNS.
# docs/guide.md, part 5, has each one. Afterwards run this step, which
# notes that you are finished.
wanted(){ :; }
finished(){ [ -f "$STATE/accounts-done" ]; }
perform(){
  [ -t 0 ] || person "Follow docs/guide.md, part 5, then run this yourself: sudo ./install.sh run accounts"
  local a
  curl -s -m 5 http://127.0.0.1:8096/System/Info/Public | grep -q '"StartupWizardCompleted":true' || stop "Jellyfin's first start isn't finished: open http://$(get LAN_IP):8096 before the firewall, or https://$(get TS_HOST)/movies/"
  read -rp "  Does your router hand out $(get LAN_IP) as the DNS server? (yes/no) " a; [ "$a" = yes ] || stop "Do that first, so your devices use the ad blocker"
  touch "$STATE/accounts-done"
}
