# What was tested

The kit was made from a home server in daily use. It is tried on a Debian 13 virtual machine (ARM, 3 GB of memory or less), with a pretend router, phone and camera on a separate network.

## Worked with this version
- **Updating** a server from the previous version: the settings, then `apps`, `hub`, `speed`, `upkeep`, `telegram`, `firewall` and `display`. Turning `SPEED` and `TELEGRAM` off and on again
- The home, System, Network, Monitors and Speed test pages in Chrome and in Safari's engine, with all optional parts and with none, on a computer and a phone size
- One real speed test. On a narrow phone the System page has no room for its status line; the Health widget shows the same
- The Telegram step, from the key to the first message, against a pretend Telegram, and the alerts with made-up faults
- Safe mode: the server and an app lost the internet, the pages and films still opened from the pretend phone, and all came back afterwards
- The log and refresh times refusing without the password, and the test passwords not appearing in the log
- Adding and removing a VPN country, with a made-up file
- File sharing: a program that asked for no encryption still got an encrypted connection, and one older than SMB 3 was refused; signing is required
- Security headers on the hub pages (not the proxied apps) — all pages rendered with no Content-Security-Policy errors in Chrome
- fail2ban caught an SSH brute-force burst (its journal match now reads `sshd-session`) and banned the source
- A backup, and `install.sh check`

## Worked with an earlier version, not repeated
- **Installing everything from nothing.** This version was only installed over the previous one
- Everything starting again by itself after a restart, with the encrypted data drive
- Wrong answers in setup, refusing the system drive and a mistyped name, encrypted swap
- The firewall undoing itself when nobody confirms it, and only the five intended ports open
- The person-only steps refusing to run without a real terminal
- Removing the kit. `tools/uninstall.sh` has since learned to remove the newer parts, and that is untested

## Only used on the original server, not tested with the kit
- Real Telegram messages, and the weekly restart
- Tailscale after signing in: certificate, exit node, access rules. The test used a stand-in after the sign-in link
- The VPN exit node, which needs a paid account
- A real camera's picture
- The security chip (TPM). The test machine had none, so it used the key file instead
- Cable with Wi-Fi backup, and laptop features: battery alerts, lid, folding, turning, touch, brightness, dimming at night and sound
- An ordinary Intel or AMD computer. The original server is one, but the kit's installer ran on ARM

**Not tested anywhere for real yet:** the pages staying up while the router is off. On the original server the change passed with a pretend outage and in a simulated network, not with the router's plug pulled.

If you try one of these, a report of what happened helps others.
