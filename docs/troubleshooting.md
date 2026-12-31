# Troubleshooting

Look at `http://goto/uptime` first. On the server, start with `sudo ./install.sh status` and `sudo ./install.sh check`. For faults over time: `sudo home-diag report 24`.

| Problem | Likely cause and fix |
|---|---|
| **No websites load at home** | The server or ad blocker is off. Set the router's DNS to `1.1.1.1` for now. Then: `systemctl status AdGuardHome` |
| **No websites load, and safe mode is on** | Turn it off in the gear, at home, or on the server: `sudo systemctl disable --now homesafe` |
| **`http://goto` doesn't open** | The device doesn't use the server's DNS. Reconnect it to Wi-Fi, and turn off "Private DNS" or iCloud Private Relay to test |
| **The home page doesn't open just after a restart** | If the device has a second DNS server, it may have asked that one, and remembers the answer for a few minutes. Wait 5 minutes, or turn its Wi-Fi off and on |
| **Jellyfin says "Invalid token" with the right password** | Two sign-ins at the same moment. Close the tab, open it again and tap Sign In once |
| **Certificate warning** | You opened an IP address. Use `http://goto` or the Tailscale name |
| **Can't connect with SSH** | Wait 3 minutes: a firewall that wasn't confirmed turns off. Otherwise use the server's own keyboard |
| **`tailscale` keeps asking for HTTPS** | Admin console, DNS: turn on MagicDNS and HTTPS Certificates |
| **An exit node isn't offered** | Approve it in the admin console. If you use the access rules, check the tag and the person's group |
| **Camera not found** | Check `CAMERA_MAC` and that the camera is on: `cat /run/home-map/camera-ip` |
| **Camera found, no picture** | Wrong user, password or path: `sudo docker logs go2rtc`, then `sudo camera-secrets set` |
| **Security chip can't unlock** | Normal after a firmware or Secure Boot change. Camera: `sudo camera-secrets set`. Drive: `sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=7 /dev/PARTITION`, with your recovery key |
| **Docker download fails** | `/var/log/homeserver-kit-docker.log`. Often a full drive or a moment without internet. Run the step again |
| **Port 53 is in use** | Another DNS program runs: `sudo ss -lunp 'sport = :53'` |
| **No Telegram messages** | `systemctl status home-notify home-watch`, then `sudo home-notify test` |
| **A nightly "no internet" alert** | Your router refreshes its connection. Put the times in `REFRESH` in `files/usr/local/sbin/home-notify` and run `telegram` again |
| **The assistant doesn't answer** | `systemctl status home-ask home-codex`, then `journalctl -u home-codex -u home-ask`. If the sign-in ended: `sudo rm /var/lib/home-codex/auth.json`, then `sudo ./install.sh run assistant` in a terminal |
| **The assistant says the day's questions are used up** | 50 a day; it starts again at midnight. The number is `DAY` in `files/usr/local/sbin/home-ask` |
| **A website of yours doesn't open** | The folder in `websites` needs an `index.html`: `sudo docker logs sites`. Away from home, Tailscale's rules must allow port 9000 |
| **Print page: the printer doesn't answer** | Check `PRINTER_MAC`, that the printer is on and that AirPrint (IPP) is on in the printer's settings: `cat /etc/home-print.json`, `journalctl -u home-print` |
| **A game doesn't appear** | It must be a `.gb`, `.gbc`, `.gba`, `.nds` or `.zip` file in the `games` folder. New ones appear within a minute |
| **Network page doesn't show which devices are where** | Type the Deco or router password at `http://goto/passwords`. Then `journalctl -u home-decos -u home-router` |
| **The Deco or router reader stopped after a certificate change** | A reset or an update can change it. If you did that yourself: `sudo home-decos trust` or `sudo home-router trust` |
| **Speed test fails** | `journalctl -u home-speed -u home-speed-test`. It needs a direct way to the internet over IPv4 |
| **The pages don't open at home when the router is off** | That needs the `failover` step and at least two Wi-Fi units or a camera in your settings, on the same cable network as the server. The internet stays away, of course |
| **An old device can't open the shared files** | File sharing only accepts encrypted connections (SMB 3). Update the device, or watch through the Movies page |
| **The screen stays black** | `journalctl -u home-display -b`. Go back to text with `sudo home-screen off` |

## Undo one part
| Part | Command |
|---|---|
| Firewall | `sudo systemctl disable --now homefw homefw-ipv6.timer` |
| Safe mode | `sudo systemctl disable --now homesafe` |
| Home page on the screen | `sudo systemctl disable --now home-lid home-display` |
| Cable with Wi-Fi backup | `sudo systemctl disable --now home-net`, and `sudo mv /etc/dhcpcd.conf.before-kit /etc/dhcpcd.conf`, then restart |
| Telegram messages | `sudo systemctl disable --now home-notify home-watch home-health.timer restart-if-needed.timer` |
| Assistant | `sudo home-ask off`. For good: `ASSISTANT=no` in `./setup.sh`, then run `hub` and `upkeep` |
| Your websites | `cd /opt/apps/sites && sudo docker compose down`. The files stay |
| Speed tests | `sudo systemctl disable --now home-speed` |
| Print page | `sudo systemctl disable --now home-print` |
| Games page | `sudo systemctl disable --now home-games`. Saves stay in `/var/lib/home-games` |
| Reading the Decos or router | `sudo systemctl disable --now home-decos home-router; sudo rm -f /etc/deco-password.cred /etc/router-password.cred` |
| SSH with keys only | `sudo rm /etc/ssh/sshd_config.d/10-keys-only.conf && sudo systemctl reload ssh` |
| An app | `cd /opt/apps/APP && sudo docker compose down` |

## Remove everything
**First set your router's DNS back to automatic.** Then `sudo tools/uninstall.sh`. It stops and removes the kit's programs. It leaves your media, backups, Docker, Tailscale and `/opt/apps`, and tells you how to delete those.
