#!/bin/bash
# Run before publishing. Fails when the kit holds something personal. Your own words to look for (names, Wi-Fi name,
# usernames) go in ~/.homeserver-kit-private, one per line. That file stays outside the kit.
cd "$(dirname "$0")/.." || exit 1; bad=0
hit(){ [ -z "$2" ] || { echo "FOUND $1:"; sed 's/^/  /' <<<"$2" | cut -c1-160 | head -12; bad=1; }; }
g(){ grep -rnIE --exclude-dir=.git "$1" . | grep -vE "${2:-^$}"; }
[ -e settings.env ] && ! git check-ignore -q settings.env && hit "settings.env would be published" settings.env
hit "a private key" "$(g 'BEGIN [A-Z ]*PRIVATE KEY|^PrivateKey *= *[A-Za-z0-9+/]{40}')"
hit "an email address" "$(g '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.(com|net|org|in|io)\b' 'example\.com')"
hit "a hardware address" "$(g '\b[0-9a-fA-F]{2}(:[0-9a-fA-F]{2}){5}\b' 'aa:bb:cc|11:22:33')"
hit "a Tailscale name" "$(g '[a-z0-9-]+\.ts\.net' 'example\.ts\.net')"
hit "a home or Tailscale address" "$(g '\b(192\.168\.[0-9]+\.[0-9]+|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+)\b' '100\.64\.0\.0/10|192\.168\.0\.0/16|192\.168\.1\.(1|10|20)\b')"
hit "a drive or partition name" "$(g 'naa\.[0-9a-f]{16}|UUID=[0-9a-f]{8}-')"
own='github\.com/[^/ ]+/homeserver-kit'   # the project's public address, in docs/guide.md, holds a username
f=~/.homeserver-kit-private; if [ -s "$f" ]; then while read -r w; do [ -z "$w" ] || hit "one of your private words" "$(grep -rnIiF --exclude-dir=.git -- "$w" . | grep -vE "$own" | cut -d: -f1,2)"; done < "$f"
  [ -d .git ] && while read -r w; do [ -z "$w" ] || hit "a private word in the history" "$(git log --all --format='%h %an %ae %s' | grep -iF -- "$w"; git log --all --oneline -i -G"$(sed 's/[].[*^$\\/]/\\&/g' <<<"$w")" -- . ":!docs/guide.md" | head -3)"; done < "$f"
else echo "Note: ~/.homeserver-kit-private is missing, so only general patterns were checked"; fi
[ $bad = 0 ] && echo "Nothing personal found" || exit 1
