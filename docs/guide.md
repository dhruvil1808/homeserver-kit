# The guide

Follow the parts in order. Commands go in the server's terminal.

## 1. Install Debian
1. On another computer, download the small installer ("netinst") from [debian.org](https://www.debian.org/distrib/netinst) and write it to a USB stick, for example with balenaEtcher.
2. Start the server's computer from the stick. **Everything on the drive you choose will be erased.** If there is a second drive with files on it, unplug it until Debian is installed.
3. In the installer:
   - Leave the **root password empty**. Your own account then gets administrator rights.
   - For drives, "Guided, use entire disk" is fine. To protect the system drive too, choose "with encrypted LVM". You then type a password at every start, so the server can't restart by itself.
   - At "Software selection", choose only **SSH server** and **standard system utilities**. No desktop.
   - If you want the cable with Wi-Fi backup, install **over Wi-Fi**, so Debian saves the Wi-Fi settings.
4. In your router, find the server and **reserve its address** (often called "DHCP reservation" or "static lease"). Restart the server.

Your home network must not use addresses from 172.16 to 172.31, because Docker does. Most homes use 192.168, which is fine.

## 2. Copy the kit
On your own computer, make an SSH key if you have none (`ssh-keygen`), then give it to the server:

```
ssh-copy-id YOU@SERVER_ADDRESS
ssh YOU@SERVER_ADDRESS
```

On the server:

```
sudo apt install -y git python3
git clone https://github.com/dhruvil1808/homeserver-kit
cd homeserver-kit
```

Using an AI agent? Start it here and say: *"Read AGENTS.md and set up this server."*

## 3. Answer the questions
`./setup.sh` asks about your home and suggests answers. Run it again whenever something changes, then run the steps it affects.

- **Hardware addresses** of Wi-Fi units or the camera look like `aa:bb:cc:dd:ee:ff`. Your router's device list shows them.
- **Printer:** needs a network printer that supports AirPrint. Reserve its address in the router if you can; the server finds it by its hardware address either way.
- **Games:** downloads the free emulator EmulatorJS, 5 MB, and checks every file. You add games you own to the `games` folder.
- **Decos, router:** only for TP-Link Decos and the DZS H660GM-A fibre router. The server signs in with the owner's password and only reads. It keeps that password locked by the computer's security chip, or without one in a file only the administrator can read. Signing in may sign you out of the device's own app or page.
- **Assistant:** needs the Telegram group and a ChatGPT account of your own. The questions, and what the assistant looks up to answer them, go to OpenAI. Everybody in the group can ask.
- **Websites:** each folder in `websites` in the shared files becomes a website at home. Only plain pages; no programs run there.
- **Speed test:** yes means you accept the terms of Ookla's program ([licence](https://www.speedtest.net/about/eula), [privacy](https://www.speedtest.net/about/privacy)). Each test uses the line at full speed for some seconds, about 0.8 GB at 300 Mbps, so 95 GB a month. If your internet has a limit, say no or test less often in the gear.
- **Camera path:** the default suits Hikvision. For other makes, search for the model name and "RTSP URL". Give the camera a separate user for the server that may only watch, with its own password.

## 4. Install
```
sudo ./install.sh status
sudo ./install.sh next
```

Repeat `next` until it says everything is done. It stops when it needs you. What to expect:

| Step | What you do |
|---|---|
| `data-drive` | Choose **keep** for a drive with files, or **erase** for an empty, encrypted one. Write the recovery key on paper |
| `tailscale` | Open the link and sign in. Then follow [tailscale.md](tailscale.md) |
| `passwords` | Choose the passwords. Use a different one for each |
| `vpn` | Download a WireGuard file from your VPN service and save it as `/opt/apps/proton/countries/SERVICE--COUNTRY.conf`, such as `mullvad--japan.conf`. You can add more countries later on the VPN page |
| `telegram` | Make a bot first, see part 5 |
| `assistant` | Sign in to ChatGPT with the link and code it shows, see part 5 |
| `firewall` | Within 3 minutes, open a **new** connection and run `sudo ./install.sh keep-firewall`. Otherwise it turns itself off, so you can't lock yourself out |
| `failover` | Be at the computer, because the connection drops for a moment |

**If `failover` says Wi-Fi is not set up,** add this to `/etc/network/interfaces` with your own values, then `sudo chmod 600 /etc/network/interfaces`:

```
allow-hotplug WIFI_CARD
iface WIFI_CARD inet dhcp
	wpa-ssid YOUR_WIFI_NAME
	wpa-psk YOUR_WIFI_PASSWORD
```

`ip -br link` shows the Wi-Fi card's name; it starts with `wl`.

## 5. Accounts and your router
Open `https://` followed by the server's Tailscale name. `sudo tailscale status` shows it.

**Jellyfin** (`/movies/`): create your account and add libraries:

| Library | Folder |
|---|---|
| Movies | `/media/movies` |
| Shows | `/media/shows` |
| Home videos and photos | `/media/photos` |
| Music | `/media/music` |

Leave "Allow remote connections" **off**. Tailscale still works, because it counts as home.

**Telegram**, if you said yes to it. Messages go to one group, such as your family's:

1. In Telegram, open **@BotFather**, send `/newbot` and choose a name. It answers with a key. Treat it like a password.
2. Make a group, or choose one you have.
3. On the server, in a terminal: `sudo ./install.sh run telegram`. Paste the key, then follow the text on the screen.

Everybody in that group can see the messages, tick off reminders, and postpone or cancel a restart. The words of reminders pass through Telegram's servers; details and gift ideas stay on the board. Type `/help` in the group to see what the bot can do.

**The assistant**, if you said yes to it, comes after Telegram:

1. On the server, in a terminal: `sudo ./install.sh run assistant`. It downloads 130 MB.
2. Open the link it shows on any device, sign in to ChatGPT and type the code.
3. Send the line it shows at the end (`/owner` and a code) in the group. From then on only you can approve repairs.

Then ask in the group, for example "Server, why was the internet slow at 8?" or "Server, what is on the board this week?" It answers 50 questions a day.

**Your router:** set the DNS server for your home (in the DHCP or LAN settings) to the server's address. Remove other DNS servers, or devices will sometimes skip the ad blocker. Reconnect your devices.

> **If the server is ever off and websites don't load,** set the router's DNS back to automatic or `1.1.1.1`.

Then finish with `sudo ./install.sh run accounts`.

## 6. Check
```
sudo ./install.sh check
```

It should end with "Everything works". Restart once while you are at home, wait 3 minutes and check again. Then open `http://goto` on your phone.

Optional, so nobody at the keyboard can change how the computer starts: `sudo install -m 755 files/usr/local/sbin/lock-startup-menu /usr/local/sbin/ && sudo lock-startup-menu`

## Guests
Everybody on your home Wi-Fi can open the home page, so give visitors a guest network. You make it in the app of your router or Wi-Fi units.

**Units that run as access points** behind another router don't always keep guests apart. On TP-Link Deco the switch is "Allow Local Access" in the guest network's Advanced settings: leave it **off**. Some models don't have it.

Then test it. On a phone on the guest Wi-Fi, with mobile data and Tailscale off, websites should open, and the addresses of the server, router and camera should not.

## The home page
- **Edit** (or press and hold): move, resize, add and remove widgets. Clocks and weather have their own settings on the back: click them while editing. Each device keeps its own layout; Share and Use in the gear copy it to another one.
- **Board:** notes, to-do lists, reminders that can repeat, and birthdays.
- **Music** (`http://goto/music`): plays the songs in the `music` folder on any device, each with its own queue. New songs appear within a few minutes. Names and covers come from the files themselves.
- **Print & Scan** (`http://goto/print`, optional): prints PDFs and photos, and scans to PDF or pictures. Everyone who can open the home page can print. Nothing is kept on the server.
- **Games** (`http://goto/games`, optional): Game Boy, GBA and DS games from the `games` folder of the shared files. Pick who is playing; saves are kept on the server for each player and continue on another device.
- **Websites** (`http://goto/sites`, optional): lists the websites in the `websites` folder of the shared files. A folder with an `index.html` is a website.
- **Passwords** (`http://goto/passwords`, also in the gear): changes the System password, the shared files' password, and the ones the server uses for the camera, Decos and router. It tries a new device password first, and keeps the old one if the device refuses. Change it on the device before you change it here.
- **The gear:** look and background, refresh times, firewall, safe mode, restart, passwords, and the server's screen if it has one, which is dimmed to 20% from 23:00 to 06:00 until you change that. Changes to the server ask for the System password. Moving widgets, brightness and volume don't.
- **Monitors** (System page, or `http://goto/uptime`): **Monitors** shows how much of the time each part worked, up to a year back, and what went wrong in plain words. **Log** shows the messages behind it, after the System password. Faults and the log go back 7 days. Passwords, keys and names of websites are taken out where the page recognises them.

**Safe mode** cuts the server and its apps off from the internet, for example if you suspect a break-in. The home page, films and cameras keep working at home. Know this before you use it:
- Ad blocking, the VPN, weather, updates and access from outside stop.
- **The server then doesn't look up websites.** If it is the only DNS server your router hands out, websites stop loading at home until you turn safe mode off or change the router's DNS.
- Devices with Tailscale on can't open websites until Tailscale is turned off on them.
- You can only turn it off at home. It stays on after a restart.

## Everyday use
| To | Do |
|---|---|
| Add films, photos or music | Connect to `smb://SERVER_ADDRESS` (Mac) or `\\SERVER_ADDRESS` (Windows), then open Home |
| Change a setting | `./setup.sh`, then run the affected step again |
| Change the System password | `http://goto/passwords`. It asks for the server's login password |
| Give Jellyfin the look of the home page | Copy all of `docs/jellyfin.css` into Jellyfin's Dashboard, Branding, Custom CSS. Empty the box to undo it |
| Set a forgotten PIN again | `sudo home-password pin` |
| Change the camera's password | On the camera first, then `http://goto/passwords` |
| See what went wrong | `http://goto/uptime`, or `sudo home-diag report 24`. Every detail, second by second: `sudo home-diag details 24` |
| Add or remove a VPN country | VPN page, Edit |
| Update the kit | `git pull`, `./setup.sh` for new questions, then `sudo ./install.sh run` for `ssh`, `files`, `apps`, `upkeep`, `hub`, `speed`, `camera`, `printer`, `games`, `readers`, `vpn`, `display`, `telegram`, `assistant`, `sites`, `firewall` and `failover`, if you use them. After `vpn`, the exit node in Tailscale is called `vpn` |
| Switch the assistant off or on | The gear on the System page, or `sudo home-ask off` and `sudo home-ask on` |
| See what the assistant did | `sudo home-ask log`: who, what and when, never the words |
| Stop the Telegram messages | `sudo home-notify telegram off` |
| Restore a backup | Read `/srv/data/.system-backup/HOW-TO-RESTORE.txt` |

## Coming from an earlier version
**Before the version of 31 December 2026:** the Network page and Monitors now use the same check, so a break shows after 7 seconds on both. If you use Tailscale's access rules and turn on `SITES`, add port 9000 to them, see [tailscale.md](tailscale.md).

**Before the version of 27 December 2026:** Uptime Kuma and Speedtest Tracker are no longer part of the kit. `apps` stops them and keeps their folders, `/opt/apps/uptime-kuma` and `/opt/apps/speedtest`. Your old monitors and alerts are not carried over.

To take over your old speed results, after `speed`: `sudo home-speed import /opt/apps/speedtest/config/database.sqlite`. When you no longer need the folders, delete them yourself.
