# title: Second exit node through a WireGuard VPN
# who: person
# A person downloads one WireGuard file per country from their VPN provider and saves it as
# /opt/apps/proton/countries/SERVICE--COUNTRY.conf (small letters, such as mullvad--japan.conf), then opens a
# Tailscale link. These files hold private keys: an agent must not open or print them.
wanted(){ on VPN; }
joined(){ docker exec proton-tailscale tailscale status --json 2>/dev/null | grep -q '"BackendState": "Running"'; }
finished(){ active home-vpn && [ -s /opt/apps/proton/active-country ] && { [ "$(cat /opt/apps/proton/active-country)" = off ] || joined; }; }
perform(){
  local cur; CHANGED=
  install -d -m 700 /opt/apps/proton /opt/apps/proton/countries; put opt/apps/proton/compose.yaml; put usr/local/sbin/proton-use 755
  local c; c=$(cd /opt/apps/proton/countries && ls *.conf 2>/dev/null | head -1)
  [ -n "$c" ] || person "Save a WireGuard file from your VPN provider as /opt/apps/proton/countries/SERVICE--COUNTRY.conf, such as mullvad--japan.conf, then run this step again"
  [[ $c =~ ^[a-z0-9-]+\.conf$ ]] || stop "Use only small letters, digits and - in the file name: $c"
  chmod 600 /opt/apps/proton/countries/*.conf; cur=$(cat /opt/apps/proton/active-country 2>/dev/null)
  if [ "$cur" != off ] && { [ -n "$CHANGED" ] || ! up proton-vpn; }; then proton-use "${cur:-${c%.conf}}" >/var/log/homeserver-kit-docker.log 2>&1 || stop "The VPN did not connect. Look at: docker logs proton-vpn"; fi
  put usr/local/sbin/home-vpn 755; put etc/systemd/system/home-vpn.service; systemctl daemon-reload; systemctl enable -q home-vpn; systemctl restart home-vpn; compose goto up -d --force-recreate
  [ "$cur" = off ] && { say "The VPN is off. Choose a country on the VPN page"; return; }
  sleep 5; joined || person "Open this link to add the VPN exit node to Tailscale, then run this step again: $(docker logs proton-tailscale 2>&1 | grep -oE 'https://login\.tailscale\.com/\S+' | tail -1)"
  say "In Tailscale's admin console: approve the exit node 'vpn', give it the tag tag:vpn and turn off its key expiry (docs/tailscale.md)"
}
