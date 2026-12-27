# title: Your passwords
# who: person
# Asks for the passwords, once. They are stored as hashes or handed to the app they belong to.
# An agent must never run this step or ask you for these passwords.
wanted(){ :; }
finished(){ [ -s "$STATE/adguard.hash" ] && [ -s /var/lib/home-system/password.json ] && pdbedit -L 2>/dev/null | grep -q "^$(get OWNER):" && { ! on DISPLAY_ON || [ -s /var/lib/home-system/pin.json ]; } && { ! on CAMERA || [ -s /etc/camera-password.cred ]; }; }
perform(){
  [ -t 0 ] || person "Run this in a terminal yourself: sudo ./install.sh run passwords"
  apt_get samba samba-vfs-modules; put usr/local/sbin/home-password 755
  local p owner; owner=$(get OWNER)
  [ -s /var/lib/home-system/password.json ] || { echo; say "System password: restart, VPN, cameras and settings on the home pages"; home-password system || exit 1; }
  if on DISPLAY_ON && [ ! -s /var/lib/home-system/pin.json ]; then echo; say "PIN: only unlocks this computer's own screen"; home-password pin || exit 1; fi
  [ -s "$STATE/adguard.hash" ] || { echo; typed_password p "Ad blocker password (username $owner)" 8; ( umask 077; printf %s "$p" | python3 -Ic 'import bcrypt,sys;print(bcrypt.hashpw(sys.stdin.buffer.read(),bcrypt.gensalt(10)).decode())' > "$STATE/adguard.hash" ); }
  pdbedit -L 2>/dev/null | grep -q "^$owner:" || { echo; typed_password p "File sharing password (username $owner)" 8; printf '%s\n%s\n' "$p" "$p" | smbpasswd -s -a "$owner" >/dev/null || stop "Samba did not accept it"; }
  if on CAMERA && [ ! -s /etc/camera-password.cred ]; then echo; say "The password of the camera's user $(get CAMERA_USER)"; put usr/local/sbin/camera-secrets 755; camera-secrets set || exit 1; fi
}
