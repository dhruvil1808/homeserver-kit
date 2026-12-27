# title: Internet speed tests
# who: agent
# A test every 6 hours (change it in the gear), with a history and graphs at goto/speedtest. The test is
# Ookla's own program, downloaded from their site and run as a user without rights that can't reach your home network.
wanted(){ on SPEED; }
finished(){ active home-speed && [ -x /usr/local/lib/ookla/speedtest ] && [ "$(code /up/speed)" = 200 ]; }
perform(){
  local l=/usr/local/lib/ookla a sum t
  case $(dpkg --print-architecture) in
    amd64) a=x86_64; sum=84645c4e3daa44787ede1dc8225abcbbbc71b42703634a1dea3bf1bf1b63442f;;
    arm64) a=aarch64; sum=99ff9b62bb0b38c4c5656f97f4d0ad7906c2d5796eae0707a8d81d516238eb4b;;
    *) stop "Ookla's program is only installed on 64-bit Intel, AMD and ARM. Set SPEED=no";; esac
  if ! sha256sum -c --status <<<"$sum  $l/speedtest" 2>/dev/null; then
    t=$(mktemp -d); curl -fsS -m 60 -o "$t/s.tgz" "https://install.speedtest.net/app/cli/ookla-speedtest-1.3.0-linux-$a.tgz" && tar -xzf "$t/s.tgz" -C "$t" speedtest || stop "Can't download Ookla's program"
    sha256sum -c --status <<<"$sum  $t/speedtest" || stop "Ookla's program is not the known version, nothing installed"
    install -d -m 755 $l; install -m 755 "$t/speedtest" $l/speedtest; rm -r "$t"
  fi
  echo "nameserver 1.1.1.1" > $l/resolv.conf; chmod 644 $l/resolv.conf
  put usr/local/sbin/home-speed 755; put etc/systemd/system/home-speed.service; put etc/systemd/system/home-speed-test.service
  systemctl daemon-reload; systemctl enable -q home-speed; systemctl restart home-speed; wait_for "The speed test" 15 finished
}
