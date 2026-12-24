# title: Docker, which runs the apps
# who: agent
# Installs Docker from Docker's own repository.
wanted(){ :; }
finished(){ docker compose version && active docker && [ -f /etc/docker/daemon.json ]; }
perform(){
  install -d -m 755 /etc/apt/keyrings; curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc || stop "Can't reach Docker's site"
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian trixie stable" > /etc/apt/sources.list.d/docker.list
  put etc/docker/daemon.json; if on DATA_DRIVE; then put etc/systemd/system/docker.service.d/data.conf; fi
  apt-get update -qq; apt_get docker-ce docker-ce-cli containerd.io docker-compose-plugin
  systemctl daemon-reload; systemctl enable -q docker; systemctl restart docker
}
