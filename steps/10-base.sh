# title: System packages, automatic security updates, disk health checks
# who: agent
# Installs the tools everything else needs, sets the time zone, turns on Debian's own
# security updates (it never restarts by itself) and blocks repeated wrong SSH logins.
wanted(){ :; }
finished(){ dpkg-query -W fail2ban nftables smartmontools python3-bcrypt && active fail2ban && [ -f /etc/apt/apt.conf.d/52no-auto-reboot ] && [ "$(timedatectl show -p Timezone --value)" = "$(get TIMEZONE)" ]; }
perform(){
  apt-get update -qq || stop "No connection to Debian's servers"
  apt_get ca-certificates curl nftables fail2ban smartmontools unattended-upgrades sqlite3 python3-bcrypt python3-pil iputils-ping iproute2 iw openssh-server cryptsetup-bin systemd-cryptsetup tpm2-tools udev alsa-utils
  timedatectl set-timezone "$(get TIMEZONE)"
  printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\nAPT::Periodic::AutocleanInterval "7";\n' > /etc/apt/apt.conf.d/20auto-upgrades
  put etc/apt/apt.conf.d/52no-auto-reboot; put etc/fail2ban/jail.d/local.conf; put etc/smartd.conf
  systemctl enable -q --now fail2ban; systemctl restart fail2ban; systemctl restart smartmontools 2>/dev/null || say "No drive here reports its health (normal in a virtual machine)"
  install -d -m 750 -o root -g "$(get OWNER_GID)" /opt/apps
}
