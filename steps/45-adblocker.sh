# title: AdGuard Home, the ad blocker and DNS server
# who: agent
# Downloads AdGuard Home, checks it against the published checksums and installs its settings.
wanted(){ :; }
finished(){ active AdGuardHome && curl -s -m 5 -o /dev/null "http://127.0.0.1:3000/login.html"; }
perform(){
  [ -s "$STATE/adguard.hash" ] || person "First the passwords: sudo ./install.sh run passwords"
  local t f u; f="AdGuardHome_linux_$(dpkg --print-architecture).tar.gz"; u=https://github.com/AdguardTeam/AdGuardHome/releases/latest/download
  if [ ! -x /opt/AdGuardHome/AdGuardHome ]; then
    t=$(mktemp -d); curl -fsSL -o "$t/$f" "$u/$f" && curl -fsSL -o "$t/sums" "$u/checksums.txt" || stop "Download failed"
    (cd "$t" && grep -E " (\./)?$f\$" sums | sed 's# \./# #' | sha256sum -c --quiet) || stop "The download doesn't match its checksum"
    tar -xzf "$t/$f" -C /opt --no-same-owner && rm -rf "$t"
  fi
  if active systemd-resolved; then   # it would hold port 53
    install -d /etc/systemd/resolved.conf.d; printf '[Resolve]\nDNSStubListener=no\n' > /etc/systemd/resolved.conf.d/homeserver-kit.conf
    ln -sf /run/systemd/resolve/resolv.conf /etc/resolv.conf; systemctl restart systemd-resolved
  fi
  chmod 700 /opt/AdGuardHome
  if [ ! -f /opt/AdGuardHome/AdGuardHome.yaml ]; then
    kit put opt/AdGuardHome/AdGuardHome.yaml 600 >/dev/null || exit 1
    python3 -Ic 'import sys;p="/opt/AdGuardHome/AdGuardHome.yaml";t=open(p).read().replace("PASSWORD_HASH",open(sys.argv[1]).read().strip());open(p,"w").write(t)' "$STATE/adguard.hash"
  fi
  [ -f /etc/systemd/system/AdGuardHome.service ] || /opt/AdGuardHome/AdGuardHome -s install >/dev/null 2>&1
  systemctl enable -q AdGuardHome; systemctl restart AdGuardHome; wait_for "AdGuard Home" 20 finished
}
