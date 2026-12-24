# title: Tailscale, for access from anywhere
# who: person
# Installs Tailscale and prints a link. A person opens it and signs in. Then the admin console
# needs a few settings, listed in docs/tailscale.md. An agent may run this step and pass the link on.
wanted(){ :; }
finished(){ [ -n "$(get TS_IP)" ] && [ "$(tailscale status --json | python3 -Ic 'import json,sys;print(json.load(sys.stdin)["BackendState"])')" = Running ] && [ -s /etc/goto-cert/cert.pem ]; }
perform(){
  curl -fsSL https://pkgs.tailscale.com/stable/debian/trixie.noarmor.gpg -o /usr/share/keyrings/tailscale-archive-keyring.gpg || stop "Can't reach Tailscale's site"
  echo "deb [signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/debian trixie main" > /etc/apt/sources.list.d/tailscale.list
  put etc/sysctl.d/99-tailscale.conf; sysctl -q --system >/dev/null 2>&1; apt-get update -qq; apt_get tailscale; systemctl enable -q --now tailscaled
  local st; st=$(tailscale status --json | python3 -Ic 'import json,sys;print(json.load(sys.stdin)["BackendState"])')
  if [ "$st" != Running ]; then
    timeout 12 tailscale up --hostname="$(get NAME)" >/dev/null 2>&1
    person "Open this link and sign in, then run this step again: $(tailscale status --json | python3 -Ic 'import json,sys;print(json.load(sys.stdin).get("AuthURL") or "no link yet, run the step again")')"
  fi
  tailscale set --hostname="$(get NAME)" --ssh --advertise-exit-node --advertise-routes="$(get LAN_IP)/32" --auto-update || stop "Tailscale refused the settings"
  install -d -m 700 /etc/goto-cert
  tailscale cert --cert-file /etc/goto-cert/cert.pem --key-file /etc/goto-cert/key.pem "$(get TS_HOST)" >/dev/null 2>&1 ||
    person "In Tailscale's admin console open DNS, then turn on MagicDNS and HTTPS Certificates. Run this step again after that"
  chmod 600 /etc/goto-cert/key.pem
  kit show docs/tailscale-policy.hujson > "$STATE/tailscale-policy.hujson"
  say "Connected as $(get TS_HOST), $(get TS_IP). Now follow docs/tailscale.md: route, exit node, tag, DNS and access rules"
}
