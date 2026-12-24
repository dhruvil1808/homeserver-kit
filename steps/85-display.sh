# title: Home page on this computer's own screen
# who: agent
# Shows the home page full screen, with a screensaver, a PIN lock and an on-screen keyboard.
# On a laptop the lid, folding, turning and touch are handled too when the parts are there.
wanted(){ on DISPLAY_ON; }
finished(){ systemctl is-enabled -q home-lid && active home-lid && { active home-display || grep -qs closed /proc/acpi/button/lid/*/state; }; }
perform(){
  ls /dev/dri/card* >/dev/null 2>&1 || stop "This computer has no screen that can be used. Set DISPLAY_ON=no with ./setup.sh"
  apt_get kbd cage chromium wlr-randr fonts-noto-core dbus libpam-systemd
  getent passwd homescreen >/dev/null || useradd --system --user-group --create-home --home-dir /var/lib/homescreen --shell /usr/sbin/nologin homescreen; chmod 700 /var/lib/homescreen
  local f; for f in home-display home-rotate home-screen; do put usr/local/bin/$f 755; done; put usr/local/sbin/home-lid 755
  for f in manifest.json home.js keyboard.js lock.js; do put usr/local/share/home-button/$f; done
  put etc/chromium/policies/managed/homescreen.json; put 'etc/systemd/system/user-@@SCREEN_UID@@.slice.d/limit.conf'; put etc/systemd/logind.conf.d/lid.conf
  put etc/systemd/system/home-display.service; put etc/systemd/system/home-lid.service
  if grep -qsE 'Intel (Virtual Switches|HID switches)' /sys/class/input/input*/name; then put usr/local/sbin/home-fold 755; put etc/systemd/system/home-fold.service; systemctl enable -q home-fold; systemctl restart home-fold; fi
  if [ "$(get TOUCH_PATH)" != none ]; then put usr/local/sbin/home-touch 755; put etc/udev/rules.d/90-touch-follows-screen.rules; put etc/systemd/system/home-touch.service; put etc/systemd/system/home-touch.path; udevadm control --reload; systemctl daemon-reload; systemctl enable -q --now home-touch.path; fi
  systemctl daemon-reload; systemctl reload systemd-logind 2>/dev/null; systemctl enable -q home-lid; systemctl restart home-lid; systemctl restart home-display; wait_for "The display" 20 finished
}
