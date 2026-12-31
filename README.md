# Home server kit

Turns a spare laptop or PC into a private home server, step by step.

| You get | With |
|---|---|
| Ad blocking for every device at home | AdGuard Home |
| Your films, shows and photos | Jellyfin |
| A music player for your own songs, with covers, a queue, and lists by artist and album | This kit |
| One home page for everything, at `http://goto`, with widgets you place yourself | Caddy and small programs in this kit |
| Secure access from anywhere, nothing open on your router | Tailscale |
| A map of your home network, and uptime of everything for a year | This kit |
| A family board with notes, to-do lists, reminders and birthdays | This kit |
| One page to change the server's, camera's and readers' passwords | This kit |
| Faults in plain words, and the logs of the server and its apps for 7 days | This kit |
| Safe mode: one switch that cuts the server off from the internet | This kit |
| File sharing | Samba |
| Nightly backups, weekly updates that undo themselves if an app breaks | This kit, Borg |
| Optional: reminders and alerts in a Telegram group, with buttons and help | This kit, your own free bot |
| Optional: an assistant in that group that answers questions about the server, the board and your films, and finds the cause of faults | This kit, OpenAI's Codex, your own ChatGPT account |
| Optional: websites of your own, one folder each | This kit, Caddy |
| Optional: printing and scanning on the home page, also away from home, with an AirPrint printer | This kit |
| Optional: your own Game Boy, GBA and DS games in the browser, with each player's saves on the server | This kit, EmulatorJS |
| Optional: which device is on which Wi-Fi unit (TP-Link Deco), and the fibre signal (DZS H660GM-A router) | This kit |
| Optional: internet speed tests with graphs | This kit, Ookla's Speedtest program |
| Optional: CCTV live view, VPN exit node, wall display with screensaver, cable with Wi-Fi backup | go2rtc, gluetun, Chromium, this kit |

## What you need
- A computer you can erase, with 4 GB of memory or more (8 GB is comfortable) and **Debian 13**
- A router where you can reserve an address and change the DNS server
- A free Tailscale account
- Best: a second drive for media and backups
- 1 to 2 hours

## Start
**By hand:** follow [docs/guide.md](docs/guide.md).

**With an AI agent** such as Claude Code: install Debian and copy the kit first (guide, parts 1 and 2), then tell it: *"Read AGENTS.md and set up this server."* It does the technical steps and tells you when something needs you, such as passwords or signing in.

In short:

```
./setup.sh                      # questions about your home
sudo ./install.sh status        # the steps, and who does each one
sudo ./install.sh next          # repeat until everything is done
sudo ./install.sh check         # test the result
```

## Before you rely on it
- **It changes the whole computer**: SSH, firewall, DNS, drives. Use a fresh Debian, not a computer with other jobs.
- **When this server is off, websites may stop loading at home**, because your router sends lookups to it. The guide says how to undo that quickly.
- **The backup is inside the same computer.** Keep another copy of photos and documents elsewhere.
- Everyone on your home network can see the home page and edit the family board. If you turn them on, they can also print, play the games and open your websites. Restarting, cameras, VPN, logs and settings need a password.
- **The assistant sends data to OpenAI:** the questions, and what it looks up to answer them. See [how it works](docs/how-it-works.md#the-assistant).
- **What was tested:** see [docs/tested.md](docs/tested.md). Some parts could only be tested on the original server.

## In this folder
| | |
|---|---|
| [docs/guide.md](docs/guide.md) | The full guide |
| [AGENTS.md](AGENTS.md) | Rules and steps for AI agents |
| [docs/tailscale.md](docs/tailscale.md) | Settings in Tailscale's website, and sharing with family |
| [docs/how-it-works.md](docs/how-it-works.md) | Traffic, passwords and security |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Common faults, undoing and removing |
| `steps/` | One script per step |
| `files/` | Everything that goes on the server. `@@NAME@@` is filled in from your settings |

## Credits
The fonts are Inter, Nunito, Source Serif 4 and JetBrains Mono, under the SIL Open Font License ([licence](docs/font-license.txt)). AdGuard Home, Jellyfin, go2rtc, gluetun, Caddy, Tailscale and Borg are separate projects with their own licences. The kit downloads them and is not connected to them. EmulatorJS (GPL-3.0) is downloaded from its own site if you say yes to the games page; no games are included. Codex is a program of OpenAI (Apache-2.0); the kit downloads it from its GitHub page if you say yes to the assistant, and it works with your own ChatGPT account under OpenAI's terms. Speedtest is a program of Ookla, free for personal use only; the kit downloads it from Ookla if you say yes to its terms. Weather comes from [Open-Meteo](https://open-meteo.com). The map on the VPN page is made from [Natural Earth](https://www.naturalearthdata.com), public domain, with the borders India uses.

## Licence
[MIT](LICENSE): use and change it freely, at your own risk. The fonts have their own licence, see Credits.
