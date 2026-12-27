# title: Cable first, Wi-Fi as backup
# who: person
# Uses the network cable while it works and changes to Wi-Fi by itself when it doesn't. The cable
# borrows the Wi-Fi card's hardware address, so the server keeps one address. Needs Wi-Fi set up in
# /etc/network/interfaces, as Debian's installer does when you install over Wi-Fi.
# With two or more Wi-Fi units (or a camera), the pages also stay up at home while the router is off.
# Be at the computer for this one: the connection drops for a moment.
wanted(){ on FAILOVER; }
finished(){ systemctl is-enabled -q home-net && active home-net && [ "$(sed -n '/^# homeserver-kit: start/,/^# homeserver-kit: end/p' /etc/dhcpcd.conf)" = "$(router_off)" ]; }
# Only the router may hand out addresses (some Wi-Fi units do too when it is off), and without it the server keeps its own
router_off(){ cat <<E
# homeserver-kit: start
whitelist $(get ROUTER_IP)/32
timeout 15
lastleaseextend
fallback home
profile home
static ip_address=$(get LAN_IP)/24
static routers=$(get ROUTER_IP)
static domain_name_servers=$(get LAN_IP) 94.140.14.14
# homeserver-kit: end
E
}
perform(){
  local w; w=$(get WIFI_IF); [ "$w" != none ] || stop "No Wi-Fi card found"
  grep -qE "^\s*iface $w inet dhcp" /etc/network/interfaces && grep -qE '^\s*wpa-' /etc/network/interfaces || person "Wi-Fi is not set up in /etc/network/interfaces. docs/guide.md shows the lines to add. Don't share the Wi-Fi password with an agent"
  [ "$(get CABLE_IF)" != none ] || say "No cable adapter yet. It is used as soon as you plug one in"
  grep -qE "^\s*iface $(get CABLE_IF) " /etc/network/interfaces && person "Remove the lines for $(get CABLE_IF) from /etc/network/interfaces, because home-net now handles the cable"
  chmod 600 /etc/network/interfaces; grep -q 'interfaces.d' /etc/network/interfaces || echo 'source /etc/network/interfaces.d/*' >> /etc/network/interfaces
  [ -f /etc/dhcpcd.conf ] || stop "/etc/dhcpcd.conf is missing. This step needs dhcpcd, which Debian 13 installs by itself"
  if ! grep -q '^# homeserver-kit: start' /etc/dhcpcd.conf; then grep -qE '^\s*(interface|ssid|profile|whitelist|fallback) ' /etc/dhcpcd.conf && stop "/etc/dhcpcd.conf has settings of your own. Look at them first"; cp -p /etc/dhcpcd.conf /etc/dhcpcd.conf.before-kit; fi
  sed -i '/^# homeserver-kit: start/,/^# homeserver-kit: end/d' /etc/dhcpcd.conf; router_off >> /etc/dhcpcd.conf   # last, because a profile runs to the end of the file
  put etc/network/interfaces.d/lan; put usr/local/sbin/home-net 755; put etc/systemd/system/home-net.service
  systemctl daemon-reload; systemctl enable -q home-net; systemctl restart home-net
}
