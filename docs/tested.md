# What was tested

The kit was made from a home server in daily use. It is tried on a Debian 13 virtual machine (ARM, 3 GB of memory or less), with a pretend router, phone and camera on a separate network.

## Worked with this version (31 December 2026)
- **Updating a server from the previous version**, step by step, then turning off the new parts, **removing the kit, and installing it again** on the same machine. `install.sh check` ended with "Everything works" each time
- All pages opening without errors, and without scrolling except the board, with every optional part on and with none, in Chrome and in Safari's engine, on a computer and a phone size: 154 checks in each browser
- The fault log with made-up breaks, a busy server and a week of data, and the Network page agreeing with it: 64 checks
- **The assistant's gatekeeper**: 442 checks with made-up questions and requests, including forbidden ones
- **The assistant's lock**: 56 checks. Codex was told to run commands, read files and reach the home network, and nothing worked
- The `assistant` step with a pretend Telegram and a pretend sign-in; it stops and asks for a person when there is none. The download addresses answer, and the checksums in the kit are the ones GitHub gives for those files
- Jellyfin locked in: an update of an existing one, a start from nothing, and a made-up film played directly and converted. On the original server also with real films, subtitles and the Intel video chip
- Websites on port 9000: they open, can't reach the home page's programs, and a request from them to the hub is refused

**Not tested with this version:** a real ChatGPT sign-in and a real answer through the kit's own step, the download inside that step, a fresh installation on an empty Debian, and an ordinary Intel or AMD computer.

## Worked with the version of 29 December, not repeated
- **Updating a server from the previous version**, with all new parts on (`printer`, `games`, `readers`), then all optional parts off, then on again. `install.sh check` ended with "Everything works" with them on
- All pages opening without errors in Chrome and in Safari's engine, on a computer and a phone size, with the optional parts on and off
- Print & Scan against a pretend printer: 113 checks, with PDFs, photos, damaged and wrong files
- The emulator: every file downloaded and checked, and a small self-made Game Boy game starting in both browsers
- The programs that read the Decos and the router, against pretend ones, and their alerts
- The Passwords page refusing a wrong System password, and changing nothing when a camera, Deco or router doesn't answer
- The Network page at 20 screen sizes and in 31 situations

**Not tested with this version:** removing the kit, and a fresh installation from nothing with the new parts.

## Worked with the version of 28 December, not repeated
- **Installing everything from nothing** on a fresh Debian 13, except Telegram, swap, the cable with Wi-Fi backup and a VPN country. It took about 5 minutes of computer time, with the three app images already downloaded
- Everything starting again by itself after a restart, with the encrypted data drive
- The firewall undoing itself after exactly 3 minutes when nobody confirms it. Before this version it could take up to 4
- Turning all optional parts off, with no false faults about the missing ones
- **Removing the kit**, a restart, and installing it again. Your files and the apps' data stay
- Updating a server from the previous version: `files`, `upkeep`, `speed`, `camera`, `vpn` and `hub`
- The Music page playing songs, and the pages opening without errors, in Chrome and in Safari's engine on a computer and a phone size
- A stopped page being noticed: with Jellyfin frozen, the fault log says so within a minute

## Worked with the version of 27 December, not repeated
- Turning `SPEED` and `TELEGRAM` off and on again
- The home, System, Network, Monitors and Speed test pages in Chrome and in Safari's engine, with all optional parts and with none, on a computer and a phone size
- One real speed test.
- The Telegram step, from the key to the first message, against a pretend Telegram, and the alerts with made-up faults
- Safe mode: the server and an app lost the internet, the pages and films still opened from the pretend phone, and all came back afterwards
- The log and refresh times refusing without the password, and the test passwords not appearing in the log
- Adding and removing a VPN country, with a made-up file
- File sharing: a program that asked for no encryption still got an encrypted connection, and one older than SMB 3 was refused; signing is required
- Security headers on the hub pages (not the proxied apps) — all pages rendered with no Content-Security-Policy errors in Chrome
- fail2ban caught an SSH brute-force burst (its journal match now reads `sshd-session`) and banned the source
- A backup, and `install.sh check`
- The drive check with a USB stick that has no drive number, in a simulation: the other drives stay "available", and a missing drive is still noticed

## Worked with an earlier version, not repeated
- Wrong answers in setup, refusing the system drive and a mistyped name, encrypted swap
- Only the five intended ports being open
- The person-only steps refusing to run without a real terminal

## Only used on the original server, not tested with the kit
- Real questions to the assistant in a real Telegram group, and a repair approved with the Yes button
- A real printer, real Decos and a real H660GM-A router. Other models may answer differently
- Games for DS, and saves on real phones
- The look for Jellyfin in `docs/jellyfin.css`, with Jellyfin 12.4
- Real Telegram messages, and the weekly restart
- Tailscale after signing in: certificate, exit node, access rules. The test used a stand-in after the sign-in link
- The VPN exit node, which needs a paid account
- A real camera's picture
- The security chip (TPM). The test machine had none, so it used the key file instead
- Cable with Wi-Fi backup, and laptop features: battery alerts, lid, folding, turning, touch, brightness, dimming at night and sound
- An ordinary Intel or AMD computer. The original server is one, but the kit's installer ran on ARM

**Not tested anywhere for real yet:** the pages staying up while the router is off. On the original server the change passed with a pretend outage and in a simulated network, and has been in daily use since, but the router's plug was never pulled.

If you try one of these, a report of what happened helps others.
