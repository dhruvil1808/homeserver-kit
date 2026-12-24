# title: CCTV camera
# who: agent
# Shows the camera's live picture on the Cameras page, behind the System password.
wanted(){ on CAMERA; }
finished(){ active home-cam && active camera-secrets && up go2rtc && [ "$(code /up/cameras)" = 200 ]; }
perform(){
  [ -s /etc/camera-password.cred ] || person "First the passwords: sudo ./install.sh run passwords"
  put usr/local/sbin/wait-for-quiet-tpm 755; put usr/local/sbin/camera-secrets 755; put usr/local/sbin/home-cam 755; put etc/systemd/system/camera-secrets.service; put etc/systemd/system/home-cam.service
  install -d -m 700 /opt/apps/go2rtc; local f; for f in compose.yaml go2rtc.yaml camera.sh; do put opt/apps/go2rtc/$f; done
  systemctl daemon-reload; systemctl enable -q camera-secrets home-cam; systemctl restart camera-secrets || stop "The camera password can't be unlocked: sudo camera-secrets set"
  systemctl restart home-cam; compose go2rtc up -d --force-recreate; compose goto up -d --force-recreate; wait_for "The camera page" 30 finished
  for f in $(seq 20); do [ -s /run/home-map/camera-ip ] && break; sleep 3; done
  [ -s /run/home-map/camera-ip ] && say "Camera found" || say "The camera was not found on the network. Check CAMERA_MAC in settings.env, and that it is switched on"
}
