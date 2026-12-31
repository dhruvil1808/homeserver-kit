# title: SSH with keys only
# who: agent
# Turns off password logins over SSH. Refuses to run until your account has a key,
# because otherwise nobody could get in from another computer. Also a few safer kernel settings.
wanted(){ :; }
keys(){ grep -qE '^(ssh-|ecdsa-|sk-)' "$(getent passwd "$(get OWNER)" | cut -d: -f6)/.ssh/authorized_keys" 2>/dev/null; }
finished(){ [ -f /etc/sysctl.d/60-hardening.conf ] && sshd -T 2>/dev/null | grep -qx 'passwordauthentication no' && sshd -T | grep -qx 'permitrootlogin no'; }
perform(){
  keys || person "No SSH key for $(get OWNER) yet. On your own computer run: ssh-copy-id $(get OWNER)@$(get LAN_IP)   (first ssh-keygen if you have no key), then try again"
  put etc/sysctl.d/60-hardening.conf; sysctl -q -p /etc/sysctl.d/60-hardening.conf || stop "The kernel settings are not valid"
  put etc/ssh/sshd_config.d/10-keys-only.conf; put etc/ssh/sshd_config.d/99-hardening.conf
  sshd -t || { rm -f /etc/ssh/sshd_config.d/10-keys-only.conf /etc/ssh/sshd_config.d/99-hardening.conf; stop "SSH settings are not valid, put back"; }
  finished || { grep -rlE '^\s*(PasswordAuthentication|PermitRootLogin)' /etc/ssh/sshd_config /etc/ssh/sshd_config.d; stop "Another SSH settings file above overrides this one. Remove those lines there"; }
  systemctl reload ssh; say "Before closing this window, check from another one that you can still log in"
}
