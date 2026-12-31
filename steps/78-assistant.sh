# title: The assistant in the Telegram group
# who: person
# Answers questions such as "Server, is the internet slow?" in your Telegram group, with OpenAI's Codex and your own
# ChatGPT account. Questions and what the assistant looks up go to OpenAI. It has no command line, can't reach your home
# network or files, and can only do what is on the list in home-ask. Needs the step "telegram" first. Downloads 130 MB.
wanted(){ on ASSISTANT && on TELEGRAM; }
V=0.180.0
finished(){ [ -s /var/lib/home-codex/auth.json ] && [ -s /etc/home-codex/models.json ] && active home-ask && { active home-codex || [ -e /var/lib/home-ask/off ]; }; }
fetch(){ # the official download, only kept when its checksum is right
  local a sum t; case "$(uname -m)" in x86_64) a=x86_64; sum=5e71d014a798f154f0bf569f7b3b580b6506ddc3981fadbe8c7947c9bb8ea008;; aarch64) a=aarch64; sum=4ed8e88d543f90fb5d695303f739f3ec50a515cf1d8cf04f6c24e3d5c9b7409c;; *) stop "Codex is not made for this kind of computer";; esac
  [ "$(cat /usr/local/lib/home-codex/version 2>/dev/null)" = "$V" ] && [ -x /usr/local/lib/home-codex/codex ] && return
  say "downloading Codex $V (130 MB)"; t=$(mktemp -d) || exit 1
  curl -fsSL --retry 2 -o "$t/c.tgz" "https://github.com/openai/codex/releases/download/rust-v$V/codex-$a-unknown-linux-musl.tar.gz" && echo "$sum  $t/c.tgz" | sha256sum -c --quiet >/dev/null 2>&1 || { rm -rf "$t"; stop "Codex could not be downloaded, or its checksum was wrong"; }
  tar -xzf "$t/c.tgz" -C "$t" "codex-$a-unknown-linux-musl" && install -m 755 "$t/codex-$a-unknown-linux-musl" /usr/local/lib/home-codex/codex.new && mv /usr/local/lib/home-codex/codex.new /usr/local/lib/home-codex/codex && echo "$V" > /usr/local/lib/home-codex/version || { rm -rf "$t"; stop "Codex could not be unpacked"; }
  rm -rf "$t"
}
as_codex(){ runuser -u homecodex -- env HOME=/var/lib/home-codex CODEX_HOME=/var/lib/home-codex /usr/local/lib/home-codex/codex -c 'cli_auth_credentials_store="file"' "$@"; }
perform(){
  [ -s /var/lib/home-notify/telegram.json ] || person "First the Telegram group: sudo ./install.sh run telegram"
  getent passwd homecodex >/dev/null || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin homecodex
  install -d -m 755 /usr/local/lib/home-codex; fetch
  local f; for f in config.toml rules.md resolv.conf; do put etc/home-codex/$f; done
  for f in home-ask home-codex home-fix; do put usr/local/sbin/$f 755; done; for f in home-ask home-codex home-fix@; do put etc/systemd/system/$f.service; done
  install -d -m 700 -o homecodex -g homecodex /var/lib/home-codex; systemctl daemon-reload
  if [ ! -s /var/lib/home-codex/auth.json ]; then
    [ -t 0 ] || person "Run this in a terminal yourself, and sign in to ChatGPT with the link and code it shows: sudo ./install.sh run assistant"
    say "Sign in to ChatGPT: open the link on any device and type the code"; as_codex login --device-auth || stop "The sign-in did not work"
  fi
  if [ ! -s /etc/home-codex/models.json ]; then   # OpenAI's list of models; home-codex then takes everything but our own actions out of it
    echo "Say OK" | (cd /var/lib/home-codex && as_codex exec --disable shell_tool --disable unified_exec --ephemeral --skip-git-repo-check -s read-only -) >/dev/null 2>&1; home-codex models || stop "OpenAI's list of models could not be read. Try again in a few minutes"
  fi
  systemctl enable -q home-ask home-codex; systemctl restart home-ask home-codex home-notify; wait_for "The assistant" 15 finished
  [ -s /var/lib/home-ask/owner.json ] || { say "Last: who may press Yes on repairs? Send this in the group yourself:"; home-ask owner; }
}
