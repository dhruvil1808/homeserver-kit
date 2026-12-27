# title: Reminders and alerts in Telegram
# who: person
# Sends the family board's reminders, a morning summary, and alerts (power, internet, drives, backups, sign-ins)
# to one Telegram group, and answers /help there. First make a bot, see docs/guide.md, part 5. Its key is
# typed by a person in a terminal, and stays on the server. Also restarts the server on Sundays at 05:45,
# but only if an update needs it, the group was told at 05:15 and nobody pressed Cancel.
wanted(){ on TELEGRAM; }
finished(){ [ -s /var/lib/home-notify/telegram.json ] && active home-notify && active home-watch && systemctl is-enabled -q home-health.timer restart-check; }
perform(){
  local f; for f in home-notify home-watch restart-if-needed; do put usr/local/sbin/$f 755; done
  for f in home-notify.service home-watch.service home-health.service home-health.timer restart-if-needed.service restart-if-needed.timer restart-check.service; do put etc/systemd/system/$f; done
  systemctl daemon-reload
  [ -s /var/lib/home-notify/telegram.json ] || { [ -t 0 ] || person "Make a bot (docs/guide.md, part 5), then run this in a terminal yourself: sudo ./install.sh run telegram"; home-notify telegram || exit 1; }
  systemctl enable -q home-notify home-watch home-health.timer restart-check; systemctl restart home-notify home-watch; systemctl start home-health.timer
  if lsblk -s -n -l -o TYPE "$(findmnt -n -o SOURCE / | sed 's/\[.*//')" | grep -qx crypt; then systemctl disable -q --now restart-if-needed.timer 2>/dev/null; say "The system drive asks for a password at the start, so the server won't restart by itself"
  else systemctl enable -q --now restart-if-needed.timer; fi
  sleep 2
}
