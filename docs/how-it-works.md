# How it works

## Traffic
```
Device at home --> DNS on the server --> blocked, or looked up through Cloudflare (encrypted)
Device at home --> https on the server --> Caddy --> a page, an app or a small program
Device away    --> Tailscale (encrypted) --> the same server, the same address
```

- **Addresses.** `http://goto` only moves you to the encrypted address, the server's Tailscale name. Tailscale gets its certificate from Let's Encrypt. At home, the ad blocker answers that name with the server's home address, so traffic stays at home.
- **Caddy** (container `goto`) is the only way in to the apps. Their own ports are closed to the home network. The hub's own pages carry a Content-Security-Policy and other security headers (`nosniff`, `X-Frame-Options`, HSTS); the proxied apps keep their own.
- **Small programs** (`home-system`, `home-cam`, `home-vpn`, `home-extras`, `home-logs`, `home-speed`, `home-music`, `home-games`, `home-print`, `home-passwords`) listen on sockets in `/run`, not on network ports. Only Caddy's container has those sockets.
- **The computer's own screen** uses plain `http://goto`, which never leaves the machine.

## Network programs
| Program | Does |
|---|---|
| `home-map` | Every 10 seconds (can be changed in the gear), shows whether the router, internet, Wi-Fi units, camera and drives are there. It takes that from `home-diag`, and asks the devices itself only if `home-diag` is silent. Finds devices by hardware address, so a changed IP doesn't matter. With TP-Link Deco units it also hears which one the cable goes to |
| `home-net` | Optional. Uses the cable while the router answers over it, and Wi-Fi otherwise. When the router is silent but two other devices at home answer (Wi-Fi units, camera), it keeps the cable, so the pages still work at home. The server only takes an address from the router itself, and keeps its own when the router is off. The cable borrows the Wi-Fi card's hardware address, so the server's IP stays the same |
| `homefw-ipv6` | Every minute, puts the home's current IPv6 range in the firewall |
| `home-diag` | Every minute, logs connections, DNS, services, temperature and whether the pages really open, for 7 days. It also asks every device every 2 seconds: no answer for 7 seconds is a fault. A second, finer log keeps shorter breaks, name lookups, and what the processor, memory and drives did, for administrators only (`sudo home-diag details 24`). Never which sites are visited |
| `home-uptime` | Every minute, turns that log into the history on the Monitors page, kept for 400 days |
| `home-speed` | Optional. The speed tests and their history. Ookla's program runs as a user without rights that can reach the internet, but not the server or your home network |
| `home-notify`, `home-watch` | Optional. Reminders, the morning summary and alerts in one Telegram group. They only call out; nothing is opened to the internet |
| `home-ask`, `home-codex`, `home-fix` | Optional. The assistant, see below |
| `restart-if-needed` | Optional, with Telegram. See Data, below |
| `home-music` | Reads names and covers from the files in `/srv/data/music` for the Music page and hands out the songs. It can't change your files and has no network |
| `home-passwords` | The Passwords page. Changes ask for the System password, or for the server's login password; it tries a new device password before keeping it and never shows one |
| `home-print` | Optional. Talks to the printer itself (IPP and eSCL). Files are opened by a user without rights that can reach only the home network, and are deleted after printing. A scan can only be opened by the browser tab that made it |
| `home-games` | Optional. Lists the games in `/srv/data/games`, which it can't change, and keeps the saves in `/var/lib/home-games`. The emulator runs in the browser. Only its page may build code while running, and it can't reach other websites |
| `home-decos`, `home-router` | Optional. Sign in to the Decos or the router every 5 minutes with the owner's password and read which devices are connected, and the fibre signal. The programs contain only reading requests. They stop after a refused password, so they don't lock the device |
| `home-logs` | Shows those faults, and the system log, on the Monitors page. It only reads, has no network and can't see your media or `/opt` |

## Firewall
`/etc/homefw.nft` refuses everything that isn't listed.

| From | Allowed |
|---|---|
| Home network | SSH, DNS, home page (80, 443), your websites (9000, if you use them), files (445, encrypted and signed), camera video (8555/UDP) |
| Tailscale | Everything here. Tailscale's own access rules decide who gets what |
| Jellyfin | The internet, but not your home network or the home page |
| Anywhere | Ping, Tailscale's port (41641/UDP) |

The apps' limits matter because a request from an app would otherwise look like the computer's own screen, which may show chosen photos and try the PIN.

The apps' boxes are also locked in: Jellyfin, the home page, the websites and the camera player can't change their own programs or gain more rights, and have no more powers than they need. If a Jellyfin plugin fails with "Read-only file system", that is why.

**Safe mode** (`/etc/homesafe.nft`) is a second set of rules. While it is on, nothing passes between the server or its apps and the internet, and open connections are cut. The ad blocker answers with an error, so devices ask their other DNS server, if they have one.

## The assistant
```
Telegram group --> home-notify --> home-ask (decides) --> home-codex (Codex) --> OpenAI
                                       ^                        |
                                       +---- only the look-ups on its list
```

- **What goes to OpenAI:** the question, the last few questions of that chat, and what the assistant looks up for it: faults, internet and temperature numbers, names of devices at home, the board, what people told it to remember (where things are kept, how they want to be called), the weather, and names of films, shows, songs and games. Not sent: passwords, log lines, visited websites, addresses, the details of board items, photos and camera pictures.
- **What it can do** is a fixed list in `home-ask`, which checks every request whatever the AI says. It can look things up, change reminders and lists on the board, remember where things are kept, start votes and game nights, prepare a print or scan, and offer a repair (restart an app, a speed test, a backup). A repair starts only when the owner presses Yes, within 5 minutes.
- **`home-codex` is locked in:** its own user without rights, no command line, no way to your home network, and none of the server's logs, files or passwords. It can reach the internet, because it needs OpenAI.
- At most 50 questions a day. The gear on the System page switches it off at once.
- Text from outside, such as the name of a file, could try to mislead an AI. The fixed list and the Yes button limit what could come of that.

## Websites of your own
The app `sites` serves the folders in `/srv/data/websites` on port 9000, for the home network and Tailscale only. For a browser that is another place than the home page, so a page there can't act as a page of the hub, and the server refuses such requests. The app can only read the files and can't start a connection.

## Logs
The system log and the apps' logs are kept together for 7 full days (`/etc/systemd/journald.conf.d/keep.conf`), and the fault log too. The Log tab needs the System password once per device; a new password signs every device out. The page hides passwords, keys and website names it recognises, but treat the log as private.

## Passwords
| Secret | Kept as |
|---|---|
| System password and PIN | scrypt hash. 5 wrong tries from one device, or 20 in total, block for 15 minutes |
| Ad blocker | bcrypt hash |
| Camera | Encrypted with the security chip (TPM), opened only in memory. Without a chip, with a key file on the system drive |
| Telegram bot's key | In `/var/lib/home-notify/telegram.json`, administrator only. It is also in the backups |
| ChatGPT sign-in | In `/var/lib/home-codex`, only for the assistant's own user |
| VPN keys, Tailscale, certificate | Files, administrator only |
| SSH | Keys only, no passwords. Repeated failed attempts from any device are banned for 15 minutes (fail2ban, which reads the `sshd-session` log) |

Pages that change something need the header `X-Home` and a known host name, so other websites can't trigger them. The sign-in of the Cameras page and the log is remembered for 90 days and ends when the System password changes.

## Data
- `/srv/data` is the data drive. If the kit erased it, it is LUKS2-encrypted and unlocked at start by the security chip, bound to Secure Boot's state.
- `backup-system`, 02:30: the system drive to `/srv/data/.system-backup` with Borg, databases copied cleanly, 5 GB at most, 7 daily, 4 weekly and 6 monthly.
- `update-apps`, Sundays 03:30: one app at a time. If it doesn't work afterwards, the old version and its data return.
- Debian updates itself daily but never restarts. Without Telegram, restart now and then for new kernels. With Telegram, `restart-if-needed` looks on Sundays at 05:15: if an update needs a restart, it tells the group, which can postpone or cancel, and restarts at 05:45. It doesn't when it couldn't tell the group, without a fresh backup, or when the system drive asks for a password at the start.

## Known limits
1. **A stolen computer.** Unless you encrypted the system drive when installing Debian, somebody with the whole computer can get at its data, also on the encrypted data drive, because that unlocks by itself.
2. **Backups are in the same computer,** and don't include films and photos. For the system's part, copy the folder `/srv/data/.system-backup` to an **encrypted** USB drive now and then: the backups contain passwords and keys, and are not encrypted themselves.
3. **People on your Wi-Fi are trusted** with the home page, family board, volume and brightness. Use guest Wi-Fi for visitors, and test that it is kept apart ([guide](guide.md#guests)).
4. **Apps follow the newest version.** An update that is harmful but works would be installed.
5. **The ad blocker keeps 7 to 14 days of lookups**, because it deletes a whole file at a time. Change that on its page: Settings, General settings, Query logs configuration. Servers installed with the first version of the kit keep 90 days until you change it there.
6. **Alerts come from the server itself.** When it is off, frozen or without internet, nobody is told. Don't rely on it for safety or medicine.
7. **Everybody in the Telegram group** can cancel restarts and tick off reminders.
8. Cameras usually send their video unencrypted inside the home.
9. **Jellyfin accounts are for people you trust.** In older versions somebody with an account could use a crafted profile picture to overload Jellyfin or make it open addresses inside your home. Jellyfin's own [notice](https://github.com/jellyfin/jellyfin/security/advisories/GHSA-cf3c-8m59-2vhx) says it is fixed since 12.0; the weekly updates keep you on the newest version. This was not tried out here.
