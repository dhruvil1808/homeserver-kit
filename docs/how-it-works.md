# How it works

## Traffic
```
Device at home --> DNS on the server --> blocked, or looked up through Cloudflare (encrypted)
Device at home --> https on the server --> Caddy --> a page, an app or a small program
Device away    --> Tailscale (encrypted) --> the same server, the same address
```

- **Addresses.** `http://goto` only moves you to the encrypted address, the server's Tailscale name. Tailscale gets its certificate from Let's Encrypt. At home, the ad blocker answers that name with the server's home address, so traffic stays at home.
- **Caddy** (container `goto`) is the only way in to the apps. Their own ports are closed to the home network.
- **Small programs** (`home-system`, `home-cam`, `home-vpn`, `home-extras`) listen on sockets in `/run`, not on network ports. Only Caddy's container has those sockets.
- **The computer's own screen** uses plain `http://goto`, which never leaves the machine.

## Network programs
| Program | Does |
|---|---|
| `home-map` | Every 10 seconds, checks the router, internet, Wi-Fi units, camera and drives. Finds devices by hardware address, so a changed IP doesn't matter |
| `home-net` | Optional. Uses the cable while the router answers over it, and Wi-Fi otherwise. The cable borrows the Wi-Fi card's hardware address, so the server's IP stays the same |
| `homefw-ipv6` | Every minute, puts the home's current IPv6 range in the firewall |
| `home-diag` | Every minute, logs connections, DNS, services and temperature for 14 days. Never which sites are visited |

## Firewall
`/etc/homefw.nft` refuses everything that isn't listed.

| From | Allowed |
|---|---|
| Home network | SSH, DNS, home page (80, 443), files (445), camera video (8555/UDP) |
| Tailscale | Everything here. Tailscale's own access rules decide who gets what |
| Jellyfin, Uptime Kuma, Speedtest | The internet, but not your home network or the home page. Uptime Kuma may also check the router, ad blocker and Speedtest |
| Anywhere | Ping, Tailscale's port (41641/UDP) |

The apps' limits matter because a request from an app would otherwise look like the computer's own screen, which may show chosen photos and try the PIN.

## Passwords
| Secret | Kept as |
|---|---|
| System password and PIN | scrypt hash. 5 wrong tries from one device, or 20 in total, block for 15 minutes |
| Ad blocker | bcrypt hash |
| Camera | Encrypted with the security chip (TPM), opened only in memory. Without a chip, with a key file on the system drive |
| Speedtest admin | In `/opt/apps/speedtest/.env`, administrator only |
| VPN keys, Tailscale, certificate | Files, administrator only |
| SSH | Keys only, no passwords |

Pages that change something need the header `X-Home` and a known host name, so other websites can't trigger them. The camera page's sign-in is remembered for 90 days and ends when the System password changes.

## Data
- `/srv/data` is the data drive. If the kit erased it, it is LUKS2-encrypted and unlocked at start by the security chip, bound to Secure Boot's state.
- `backup-system`, 02:30: the system drive to `/srv/data/.system-backup` with Borg, databases copied cleanly, 5 GB at most, 7 daily, 4 weekly and 6 monthly.
- `update-apps`, Sundays 03:30: one app at a time. If it doesn't work afterwards, the old version and its data return.
- Debian updates itself daily but never restarts. Restart now and then for new kernels.

## Known limits
1. **A stolen computer.** Unless you encrypted the system drive when installing Debian, somebody with the whole computer can get at its data, also on the encrypted data drive, because that unlocks by itself.
2. **Backups are in the same computer,** and don't include films and photos.
3. **People on your Wi-Fi are trusted** with the home page, family board, volume and brightness. Use guest Wi-Fi for visitors, and test that it is kept apart ([guide](guide.md#guests)).
4. **Apps follow the newest version.** An update that is harmful but works would be installed.
5. **The ad blocker keeps 90 days of lookups.** Shorten that on its page: Settings, General settings, Query logs configuration. It deletes a whole file at a time, so entries can stay up to twice as long as you choose.
6. Cameras usually send their video unencrypted inside the home.
