#!/bin/bash
# Installs the server one step at a time. Every step can be run again safely.
#   sudo ./install.sh status          what is done, what is next, and who does it (agent or person)
#   sudo ./install.sh next            do the next step
#   sudo ./install.sh run STEP        do one step
#   sudo ./install.sh explain STEP    what a step does
#   sudo ./install.sh keep-firewall   keep the new firewall; run it from a NEW connection
#   sudo ./install.sh check           test the finished server
# Exit codes: 0 done, 1 failed, 10 a person has to do something first
set -u; cd "$(dirname "$0")" || exit 1
[ "$EUID" = 0 ] || { echo "Run it with sudo"; exit 1; }
[ -f settings.env ] || { echo "Run ./setup.sh first"; exit 1; }
[ "$(. /etc/os-release; echo "$ID$VERSION_ID")" = debian13 ] || { echo "This kit is made for Debian 13. Stopping."; exit 1; }
. lib/common.sh; umask 022; mkdir -p "$STATE"; chmod 700 "$STATE"
ids(){ local f; for f in steps/[0-9]*.sh; do f=${f##*/}; f=${f#*-}; echo "${f%.sh}"; done; }
file(){ local f; f=$(ls steps/[0-9]*-"$1".sh 2>/dev/null) || { echo "No step called $1. Steps: $(ids | tr '\n' ' ')"; exit 1; }; echo "$f"; }
field(){ sed -n "s/^# $2: //p" "$(file "$1")"; }
state(){ ( . "$(file "$1")"; if ! wanted; then echo skipped; elif finished >/dev/null 2>&1; then echo "done"; else echo "to do"; fi ); }
run(){ local f; f=$(file "$1") || { echo "$f"; exit 1; }; echo "== $1: $(field "$1" title)"
  ( . "$f"; wanted || { say "Not wanted in your settings"; exit 0; }; perform ); local rc=$?
  [ $rc = 0 ] || return $rc; [ "$(state "$1")" = "to do" ] && { echo "  The step ran, but its check still fails"; return 1; }; echo "  $(state "$1")"; }
following(){ local s; for s in $(ids); do [ "$(state "$s")" = "to do" ] && { echo "$s"; return; }; done; }
case "${1:-status}" in
  status) printf '%-14s %-7s %-8s %s\n' STEP WHO STATE WHAT; for s in $(ids); do printf '%-14s %-7s %-8s %s\n' "$s" "$(field "$s" who)" "$(state "$s")" "$(field "$s" title)"; done;;
  next) s=$(following); [ -n "$s" ] || { echo "Everything is done. Now: sudo ./install.sh check"; exit 0; }; run "$s";;
  run) run "${2:?which step?}";;
  explain) sed -n 's/^# \{0,1\}//p' "$(file "${2:?which step?}")" | sed '/^!/d';;
  keep-firewall) systemctl stop homefw-undo.timer 2>/dev/null; active homefw || { echo "The firewall is off: the time ran out. Run the firewall step again"; exit 1; }; systemctl enable -q homefw homefw-ipv6.timer; touch "$STATE/firewall-kept"; echo "Firewall kept";;
  check) exec tools/check.sh;;
  *) sed -n '2,10s/^# \{0,1\}//p' "$0"; exit 1;;
esac
