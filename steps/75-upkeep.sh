# title: Backups, app updates, certificate renewal and the fault log
# who: agent
# Nightly backup of the system drive to the data drive, app updates on Sundays that undo
# themselves when an app breaks, and a check every minute that helps trace faults and fills the Monitors page.
wanted(){ :; }
T="update-apps renew-goto-cert home-uptime"
finished(){ systemctl is-enabled -q update-apps.timer renew-goto-cert.timer home-uptime.timer && active home-diag && [ -s /opt/apps/goto/site/uptime.json ] && { ! on DATA_DRIVE || { systemctl is-enabled -q backup-system.timer && ls /srv/data/.system-backup/repo/config; }; }; }
perform(){
  apt_get traceroute   # finds the first station of your internet provider, to see where a break is
  local t; if on DATA_DRIVE; then T="$T backup-system"; apt_get borgbackup; fi
  for t in $T; do put usr/local/sbin/$t 755; put etc/systemd/system/$t.service; put etc/systemd/system/$t.timer; done
  put usr/local/sbin/home-diag 755; put etc/systemd/system/home-diag.service; systemctl daemon-reload
  for t in $T; do systemctl enable -q --now $t.timer; done; systemctl enable -q home-diag; systemctl restart home-diag
  rm -f /etc/backup-system.token   # was for Uptime Kuma, in earlier versions
  on TELEGRAM || systemctl disable -q --now home-notify home-watch home-health.timer restart-if-needed.timer restart-check 2>/dev/null
  if on DATA_DRIVE; then say "making a backup, the first one takes a few minutes"; /usr/local/sbin/backup-system | sed 's/^/  /'; [ "${PIPESTATUS[0]}" = 0 ] || stop "The backup failed"; kit put srv/data/.system-backup/HOW-TO-RESTORE.txt 600 >/dev/null; fi
  systemctl start home-uptime.service; wait_for "The Monitors page" 50 finished
}
