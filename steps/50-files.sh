# title: File sharing on the home network
# who: agent
# Shares /srv/data as "Home" for your account only, on the home network and Tailscale.
wanted(){ :; }
finished(){ active smbd && grep -q '^\[Home\]' /etc/samba/smb.conf; }
perform(){
  apt_get samba samba-vfs-modules; [ -d /srv/data ] || install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" /srv/data
  local f; if ! on DATA_DRIVE; then for f in movies shows photos music; do install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" "/srv/data/$f"; done; fi
  put etc/samba/smb.conf; testparm -s >/dev/null 2>&1 || stop "Samba settings are not valid"
  systemctl disable -q --now nmbd 2>/dev/null; systemctl enable -q smbd; systemctl restart smbd
}
