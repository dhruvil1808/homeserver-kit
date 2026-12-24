# title: Cable first, Wi-Fi as backup
# who: person
# Uses the network cable while it works and changes to Wi-Fi by itself when it doesn't. The cable
# borrows the Wi-Fi card's hardware address, so the server keeps one address. Needs Wi-Fi set up in
# /etc/network/interfaces, as Debian's installer does when you install over Wi-Fi.
# Be at the computer for this one: the connection drops for a moment.
wanted(){ on FAILOVER; }
finished(){ systemctl is-enabled -q home-net && active home-net; }
perform(){
  local w; w=$(get WIFI_IF); [ "$w" != none ] || stop "No Wi-Fi card found"
  grep -qE "^\s*iface $w inet dhcp" /etc/network/interfaces && grep -qE '^\s*wpa-' /etc/network/interfaces || person "Wi-Fi is not set up in /etc/network/interfaces. docs/guide.md shows the lines to add. Don't share the Wi-Fi password with an agent"
  [ "$(get CABLE_IF)" != none ] || say "No cable adapter yet. It is used as soon as you plug one in"
  grep -qE "^\s*iface $(get CABLE_IF) " /etc/network/interfaces && person "Remove the lines for $(get CABLE_IF) from /etc/network/interfaces, because home-net now handles the cable"
  chmod 600 /etc/network/interfaces; grep -q 'interfaces.d' /etc/network/interfaces || echo 'source /etc/network/interfaces.d/*' >> /etc/network/interfaces
  put etc/network/interfaces.d/lan; put usr/local/sbin/home-net 755; put etc/systemd/system/home-net.service
  systemctl daemon-reload; systemctl enable -q home-net; systemctl restart home-net
}
