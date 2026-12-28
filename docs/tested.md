# What was tested

The kit was made from a home server in daily use. It is tried on a Debian 13 virtual machine (ARM, 3 GB of memory or less), with a pretend router, phone and camera on a separate network.

## Worked with this version (28 December 2026)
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
- The look for Jellyfin in `docs/jellyfin.css`, with Jellyfin 12.4
- Real Telegram messages, and the weekly restart
- Tailscale after signing in: certificate, exit node, access rules. The test used a stand-in after the sign-in link
- The VPN exit node, which needs a paid account
- A real camera's picture
- The security chip (TPM). The test machine had none, so it used the key file instead
- Cable with Wi-Fi backup, and laptop features: battery alerts, lid, folding, turning, touch, brightness, dimming at night and sound
- An ordinary Intel or AMD computer. The original server is one, but the kit's installer ran on ARM

**Not tested anywhere for real yet:** the pages staying up while the router is off. On the original server the change passed with a pretend outage and in a simulated network, not with the router's plug pulled.

If you try one of these, a report of what happened helps others.
