# Instructions for AI agents

You are helping a person set up a home server with this kit. They may not be technical. Explain in plain words what you are about to do and what they need to do.

## Rules
1. **Never ask for, read, print or type a password, PIN, recovery key, private key or Wi-Fi password.** The person types them in their own terminal. If one appears in your output, tell them to change it.
2. **Never run `data-drive`, `passwords`, `accounts`, `telegram` or `assistant` for the first time**, and never answer their questions through a simulated terminal. They refuse to run without a real one. This is on purpose.
3. **Never erase, format or partition anything**, and never edit `/etc/fstab` or `/etc/crypttab` yourself. Only the steps do that.
4. **Get a yes before** `ssh`, `swap`, `firewall`, `display`, `failover`, `telegram`, `assistant`, safe mode and any restart. Say what could go wrong.
5. Don't open: `/opt/apps/*/.env`, `/opt/apps/proton/`, `/etc/homeserver-kit/*.hash`, `/etc/*.cred`, `/etc/homedata.key`, `/var/lib/home-notify/`, `/run/camera-secrets/`, `/var/lib/home-system/`, `/var/lib/home-codex/`, `/var/lib/home-ask/`, `/etc/network/interfaces`.
6. Don't open ports on the router, turn on remote access in apps or weaken a check to make a step pass.
7. Change `settings.env` only with `./setup.sh`. Don't edit installed files by hand: edit `files/` and run the step again.
8. Report results as they are. "The step ran" isn't the same as "it works": the state must say `done`.

## Before you start
Check these, and stop if one is wrong:

```
. /etc/os-release; echo $PRETTY_NAME        # must be Debian 13
sudo -n true && echo "sudo works"           # if not, the person runs the sudo commands
systemctl list-units --type=service --state=running --no-pager    # should be a fresh system
```

If you work from another computer, connect with SSH using a key. Ask the person for the address and username.

## Step 1: settings
Ask the person the questions below in one message, then run setup without prompts:

`./setup.sh --defaults KEY=VALUE ...`   (quote values with spaces)

| Key | Ask or find out |
|---|---|
| `NAME`, `STATION`, `TIMEZONE` | Suggest `homeserver`, `Home` and the detected zone |
| `ROUTER_IP`, `LAN_IP` | Detected. The person must **reserve `LAN_IP` in the router** first |
| `ROUTER_NAME` | What they call it |
| `WIFI_UNITS` | Extra Wi-Fi units: `Living room=aa:bb:cc:dd:ee:ff,Study=...`. Optional |
| `DATA_DRIVE` | `yes` if there is a second drive for media |
| `CAMERA`, `CAMERA_MAC`, `CAMERA_USER`, `CAMERA_PORT`, `CAMERA_PATH` | Only if they have an RTSP camera. Never the password |
| `PRINTER`, `PRINTER_MAC` | `yes` if they have a network printer that supports AirPrint |
| `GAMES` | `yes` for a page that plays their own Game Boy, GBA and DS games. Downloads EmulatorJS (GPL-3.0). Never look for or download games |
| `DECOS` | `yes` only if `WIFI_UNITS` are TP-Link Decos. The person types the Deco password later, on the Passwords page |
| `ROUTER_READ` | `yes` only if the router is a DZS H660GM-A. Other routers: `no` |
| `SPEED` | `yes` for a speed test every 6 hours. **The person must accept Ookla's terms themselves** (speedtest.net/about/eula and /privacy); never answer this for them. Uses about 95 GB a month on a 300 Mbps line |
| `TELEGRAM` | `yes` to get reminders and alerts in a Telegram group. The server then also restarts itself on some Sundays, see `explain telegram` |
| `ASSISTANT` | `yes` for an AI that answers questions in the Telegram group. Needs `TELEGRAM=yes` and their own ChatGPT account. **Tell them first** that questions and what it looks up go to OpenAI, and let them decide |
| `SITES` | `yes` to host simple websites of their own at home, on port 9000 |
| `VPN` | `yes` if they have a VPN that gives WireGuard files |
| `DISPLAY_ON` | `yes` to show the home page on the computer's own screen |
| `FAILOVER` | `yes` only if both cable and Wi-Fi are there |

A wrong value stops with a message naming the key. Show the person the finished `settings.env`.

## Step 2: the installation
Repeat:

1. `sudo ./install.sh status` shows `STEP WHO STATE WHAT`.
2. Take the first step that is `to do`. Read it with `sudo ./install.sh explain STEP`.
3. If WHO is `agent`: `sudo ./install.sh run STEP`. If WHO is `person`: see the table.
4. Read the exit code.

| Exit code | Meaning | What you do |
|---|---|---|
| 0 | Done, or skipped | Check that the state is `done`, go on |
| 10 | A person is needed | Pass on the line after `PERSON NEEDED`, wait, run the step again |
| 1 | Failed | Read the line after `STOP`, then `docs/troubleshooting.md`. Fix the cause. Don't run the same thing more than twice without a new idea |

Every step can be run again safely. `apps`, `display`, `upkeep` and `assistant` can take several minutes.

## What the person does

| Step | Tell them |
|---|---|
| Before you start | Install Debian, reserve the address in the router, copy the kit (guide, parts 1 and 2) |
| `ssh` | Only if there is no key: run `ssh-copy-id`. Afterwards, check that a new login works |
| `data-drive` | Run `sudo ./install.sh run data-drive` themselves. It can erase a drive, and shows a recovery key **once**, to write on paper. They must not paste it to you |
| `tailscale` | You may run this step. They open the link and sign in, then follow `docs/tailscale.md` |
| `passwords` | Run `sudo ./install.sh run passwords` themselves |
| `vpn` | Save one WireGuard file on the server, then open the link. More countries can be added later on the VPN page. You may run the step, but not open the files |
| `readers` | You may run the step. Afterwards they open `/passwords` on the hub and type the password of the Decos or the router there. Don't guess it: wrong tries can lock the device |
| `telegram` | Make a bot (guide, part 5), then run `sudo ./install.sh run telegram` themselves the first time. The bot's key is a password: they must not paste it to you |
| `assistant` | After `telegram`. Run `sudo ./install.sh run assistant` themselves the first time: they open a link and sign in to ChatGPT. The code shown is for them only. At the end they send `/owner CODE` in the group, so only they can approve repairs |
| `firewall` | You run it. Within 3 minutes, **you or they** open a **new** SSH connection and run `sudo ./install.sh keep-firewall`. If that connection fails, do nothing: the firewall turns itself off |
| `failover` | Be at the computer. If Wi-Fi isn't set up, they add it themselves |
| `accounts` | Guide, part 5: Jellyfin, the router's DNS. Then run `sudo ./install.sh run accounts` themselves |

## Step 3: prove it
1. `sudo ./install.sh check` must end with `Everything works`.
2. Ask before restarting the server. After it, wait 3 minutes and run the check again.
3. Ask the person to open `http://goto` on their phone at home, then `https://` with the server's Tailscale name on mobile data.
4. Tell them what was skipped, what you couldn't test, and three things to keep: the recovery key, the System password, and how to undo the router's DNS if the server is off.
