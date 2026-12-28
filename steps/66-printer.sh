# title: Print and scan from the home page
# who: agent
# The Print & Scan page: prints PDFs and photos, and scans from the glass or the feeder, also away from home.
# Needs a network printer that supports AirPrint (IPP with PDF), and eSCL for scanning. Prints nothing by itself.
# Everyone who can open the home page can print. A scan can only be opened by the browser tab that made it.
wanted(){ on PRINTER; }
finished(){ active home-print && [ "$(code /api/print/health)" = 200 ] && [ "$(code /print)" = 200 ]; }
perform(){
  apt_get poppler-utils fonts-liberation python3-pil
  getent passwd homeprint >/dev/null || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin homeprint
  kit map | grep -q changed && systemctl restart home-map
  put usr/local/sbin/home-print 755; put etc/systemd/system/home-print.service
  systemctl daemon-reload; systemctl enable -q home-print; systemctl restart home-print; put opt/apps/goto/Caddyfile
  compose goto up -d --force-recreate; wait_for "The Print & Scan page" 30 finished
}
