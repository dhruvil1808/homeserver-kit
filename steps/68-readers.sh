# title: Which device is on which Wi-Fi unit, and the fibre signal
# who: agent
# Lets the server sign in to TP-Link Decos or a DZS H660GM-A fibre router every 5 minutes. It only reads: names of
# devices for the Network page, and the fibre line for the Monitors page. The person types each password afterwards
# on the Passwords page of the hub. Until then the readers wait. Off for all other brands.
wanted(){ on DECOS || on ROUTER_READ; }
finished(){ { ! on DECOS || systemctl is-enabled -q home-decos; } && { ! on ROUTER_READ || systemctl is-enabled -q home-router; }; }
reader(){ # reader NAME USER PASSWORD-FILE WHAT
  getent passwd "$2" >/dev/null || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin "$2"
  put "usr/local/sbin/$1" 755; put "etc/systemd/system/$1.service"; systemctl daemon-reload; systemctl enable -q "$1"
  if [ -s "$3" ]; then systemctl restart "$1"; else say "The person now types the password of the $4 at https://$(get TS_HOST)/passwords"; fi
}
perform(){
  if on DECOS; then apt_get python3-cryptography; reader home-decos homedecos /etc/deco-password.cred Decos; fi
  if on ROUTER_READ; then reader home-router homerouter /etc/router-password.cred router; fi
  systemctl restart home-map home-passwords
  if active home-watch; then put etc/systemd/system/home-watch.service; systemctl daemon-reload; systemctl restart home-watch; fi   # it may now read the lists
}
