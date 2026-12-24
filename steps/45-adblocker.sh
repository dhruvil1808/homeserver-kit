# title: AdGuard Home, the ad blocker and DNS server
# who: agent
# Downloads AdGuard Home, checks it against the published checksums and installs its settings.
wanted(){ :; }
lists(){ [ -n "$(find /opt/AdGuardHome/data/filters -name "[0-9]*.txt" -size +10k 2>/dev/null | head -1)" ]; }   # without a block list it runs, but blocks nothing
finished(){ active AdGuardHome && lists && curl -s -m 5 -o /dev/null "http://127.0.0.1:3000/login.html"; }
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
  systemctl enable -q AdGuardHome; active AdGuardHome || systemctl start AdGuardHome
  if ! lists; then   # AdGuard Home gives up quickly on a slow connection, so the first list is fetched here
    say "downloading the block list"; t=$(mktemp)
    if curl -fsSL --retry 5 --retry-all-errors --connect-timeout 15 -m 600 -o "$t" https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt && [ "$(grep -c '^||' "$t")" -gt 1000 ]
    then systemctl stop AdGuardHome; install -d -m 700 /opt/AdGuardHome/data /opt/AdGuardHome/data/filters; install -m 600 "$t" /opt/AdGuardHome/data/filters/1.txt; rm -f "$t"
    else rm -f "$t"; stop "The block list could not be downloaded, so ads are not blocked yet. Run this step again later"; fi
  fi
  systemctl restart AdGuardHome; wait_for "AdGuard Home" 20 finished
}
