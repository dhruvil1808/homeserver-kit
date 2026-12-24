# Shared by install.sh and the steps
KIT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); STATE=/etc/homeserver-kit
kit(){ python3 -I "$KIT/lib/kit.py" "$@"; }
get(){ kit get "$1"; }
on(){ [ "$(get "$1")" = yes ]; }
say(){ printf '  %s\n' "$*"; }
stop(){ printf '  STOP: %s\n' "$*" >&2; exit 1; }
person(){ printf '\n  PERSON NEEDED: %s\n' "$*"; exit 10; }      # exit code 10 means a person has to do something first
CHANGED=
put(){ local r; r=$(kit put "$1" "${2:-644}") || exit 1; [ -z "$r" ] || { CHANGED=1; say "installed $r"; }; }
apt_get(){ local miss=() p; for p in "$@"; do dpkg-query -W -f '${Status}' "$p" 2>/dev/null | grep -q "ok installed" || miss+=("$p"); done
  [ ${#miss[@]} = 0 ] && return; say "installing ${miss[*]}"; DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 install -y -qq "${miss[@]}" >/var/log/homeserver-kit-apt.log 2>&1 || stop "Installing packages failed, see /var/log/homeserver-kit-apt.log"; }
active(){ systemctl is-active -q "$1"; }
code(){ curl -s -m 8 -o /dev/null -w '%{http_code}' -H 'Host: goto' "http://127.0.0.1$1"; }
wait_for(){ local what=$1 n=$2; shift 2; for ((i=0;i<n;i++)); do "$@" && return; sleep 2; done; stop "$what did not start. Look at: docker ps -a ; journalctl -p err -b"; }
up(){ docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null | grep -q true; }
compose(){ (cd "/opt/apps/$1" && shift && docker compose "$@") >/var/log/homeserver-kit-docker.log 2>&1 || stop "Docker failed for $1, see /var/log/homeserver-kit-docker.log"; }
typed_password(){ # typed_password VARIABLE "question" minimum-length
  local a b; [ -t 0 ] || stop "This asks for passwords, so a person must run it in a terminal"
  while :; do read -rsp "  $2: " a; echo; [ ${#a} -ge "$3" ] || { say "At least $3 characters"; continue; }; read -rsp "  Again: " b; echo; [ "$a" = "$b" ] && break; say "They don't match"; done
  printf -v "$1" %s "$a"; }
