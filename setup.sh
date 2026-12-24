#!/bin/bash
# Asks about your home and writes settings.env. Safe to run again: it offers your last answers.
# Without questions:  ./setup.sh --defaults NAME=homeserver CAMERA=no ...
cd "$(dirname "$0")" || exit 1
command -v python3 >/dev/null || { echo "First run: sudo apt install python3"; exit 1; }
[ "$(. /etc/os-release 2>/dev/null; echo "$ID$VERSION_ID")" = debian13 ] || { echo "This kit is made for Debian 13. Stopping."; exit 1; }
exec python3 -I lib/kit.py ask "$@"
