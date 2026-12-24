# title: Backups, app updates, certificate renewal and the fault log
# who: agent
# Nightly backup of the system drive to the data drive, app updates on Sundays that undo
# themselves when an app breaks, and a check every minute that helps trace faults.
wanted(){ :; }
T="update-apps renew-goto-cert"
finished(){ systemctl is-enabled -q update-apps.timer renew-goto-cert.timer && active home-diag && { ! on DATA_DRIVE || { systemctl is-enabled -q backup-system.timer && ls /srv/data/.system-backup/repo/config; }; }; }
perform(){
  local t; if on DATA_DRIVE; then T="$T backup-system"; apt_get borgbackup; fi
  for t in $T; do put usr/local/sbin/$t 755; put etc/systemd/system/$t.service; put etc/systemd/system/$t.timer; done
  put usr/local/sbin/home-diag 755; put etc/systemd/system/home-diag.service; systemctl daemon-reload
  for t in $T; do systemctl enable -q --now $t.timer; done; systemctl enable -q home-diag; systemctl restart home-diag
  if on DATA_DRIVE; then say "making a backup, the first one takes a few minutes"; /usr/local/sbin/backup-system | sed 's/^/  /'; [ "${PIPESTATUS[0]}" = 0 ] || stop "The backup failed"; kit put srv/data/.system-backup/HOW-TO-RESTORE.txt 600 >/dev/null; fi
}
