#!/usr/bin/python3 -I
"""Settings and templates. Used by setup.sh and install.sh.
  kit.py ask [--defaults] [KEY=VALUE ...]   ask the questions, or take answers from the command line; writes settings.env
  kit.py get KEY                            one value, also the ones worked out from this computer
  kit.py put PATH MODE                      fill in files/PATH and install it at /PATH; prints where, if it differed
  kit.py show FILE                          print one of the kit's files with your values filled in
  kit.py map                                write /etc/home-map.json and /etc/home-print.json"""
import glob, grp, ipaddress, json, os, pwd, re, socket, ssl, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); FILE = ROOT + "/settings.env"
def out(*a):
    try: return subprocess.run(a, capture_output=True, text=True, timeout=20).stdout
    except (OSError, subprocess.TimeoutExpired): return ""
def read(p):
    try: return open(p).read().strip()
    except OSError: return ""
MAC = r"[0-9a-f]{2}(:[0-9a-f]{2}){5}"
def route(): return (json.loads(out("ip", "-4", "-j", "route", "show", "default") or "[]") or [{}])[0]
def own_ip():
    r = json.loads(out("ip", "-4", "-j", "route", "get", route().get("gateway", "1.1.1.1")) or "[]"); return r[0].get("prefsrc", "") if r else ""
def router_url():
    ip = have.get("ROUTER_IP") or route().get("gateway", "")
    try:
        c = ssl.create_default_context(); c.check_hostname = False; c.verify_mode = ssl.CERT_NONE   # home routers sign their own certificates
        with socket.create_connection((ip, 443), 3) as s, c.wrap_socket(s): return f"https://{ip}"
    except OSError: return f"http://{ip}"
def user(): return os.environ.get("SUDO_USER") or pwd.getpwuid(os.getuid()).pw_name
def ip4(v): return ipaddress.IPv4Address(v).is_private
def yes(v): return v in ("yes", "no")
def units(v): return not v or all(re.fullmatch(r"[A-Za-z0-9 ]{1,20}=" + MAC, x) for x in v.split(","))
def plain(v): return re.fullmatch(r"[A-Za-z0-9 .\-]{1,24}", v)
# name, question, default, check, only asked when
ASK = [
 ("OWNER", "Your username on this computer", user, lambda v: re.fullmatch(r"[a-z_][a-z0-9_-]{0,30}", v) and v != "root" and pwd.getpwnam(v).pw_uid >= 1000, None),
 ("NAME", "A short name for this server, letters only", lambda: "homeserver", lambda v: re.fullmatch(r"[a-z][a-z0-9-]{0,14}", v) and v not in ("goto", "proton", "vpn"), None),
 ("STATION", "The title in the corner of the home page", lambda: "Home", plain, None),
 ("TIMEZONE", "Your time zone", lambda: out("timedatectl", "show", "-p", "Timezone", "--value").strip() or "Etc/UTC", lambda v: re.fullmatch(r"[A-Za-z0-9_+/-]+", v) and os.path.isfile("/usr/share/zoneinfo/" + v), None),
 ("ROUTER_IP", "Your router's address", lambda: route().get("gateway", ""), ip4, None),
 ("LAN_IP", "This server's address (reserve it in your router first)", own_ip, ip4, None),
 ("ROUTER_NAME", "What to call your router", lambda: "Main router", plain, None),
 ("ROUTER_URL", "Your router's settings page", router_url, lambda v: re.fullmatch(r"https?://[0-9.]+(:\d+)?", v), None),
 ("WIFI_UNITS", "Extra Wi-Fi units to show, up to 4, as Name=hardware address, separated by commas (blank for none)", lambda: "", units, None),
 ("DATA_DRIVE", "Is there a second drive for movies, photos and backups? (yes/no)", lambda: "yes" if len(disks()) > 1 else "no", yes, None),
 ("CAMERA", "Show a CCTV camera? (yes/no)", lambda: "no", yes, None),
 ("CAMERA_MAC", "The camera's hardware address", lambda: "", lambda v: re.fullmatch(MAC, v), "CAMERA"),
 ("CAMERA_USER", "The camera's username", lambda: "homeserver", lambda v: re.fullmatch(r"[A-Za-z0-9_.-]{1,32}", v), "CAMERA"),
 ("CAMERA_PORT", "The camera's RTSP port", lambda: "554", lambda v: 0 < int(v) < 65536, "CAMERA"),
 ("CAMERA_PATH", "The camera's RTSP path (this default suits Hikvision)", lambda: "/Streaming/Channels/102", lambda v: re.fullmatch(r"/[A-Za-z0-9/_.?=&-]*", v), "CAMERA"),
 ("DECOS", "Are the extra Wi-Fi units TP-Link Decos? Then the server can read which device is on which one, with your Deco password (yes/no)", lambda: "no", yes, "WIFI_UNITS"),
 ("ROUTER_READ", "Is your router a DZS H660GM-A fibre router? Then the server can read its fibre signal and devices, with the router's password (yes/no)", lambda: "no", yes, None),
 ("PRINTER", "Print and scan on the home page, with a network printer that supports AirPrint? (yes/no)", lambda: "no", yes, None),
 ("PRINTER_MAC", "The printer's hardware address", lambda: "", lambda v: re.fullmatch(MAC, v), "PRINTER"),
 ("GAMES", "A page for playing your own Game Boy, GBA and DS games? Downloads the free emulator EmulatorJS, 5 MB (yes/no)", lambda: "no", yes, None),
 ("SPEED", "Test the internet speed every 6 hours, about 95 GB a month at 300 Mbps? It uses Ookla's Speedtest program, free for personal use: yes means you accept its terms at speedtest.net/about/eula and /privacy (yes/no)", lambda: "no", yes, None),
 ("TELEGRAM", "Send reminders and alerts to a Telegram group? Needs a free bot of your own (yes/no)", lambda: "no", yes, None),
 ("ASSISTANT", "Let an AI answer questions in that group? It uses OpenAI's Codex with your own ChatGPT account; questions and what it looks up go to OpenAI (yes/no)", lambda: "no", yes, "TELEGRAM"),
 ("SITES", "Host simple websites of your own, for your home network and Tailscale, on port 9000? (yes/no)", lambda: "no", yes, None),
 ("VPN", "Offer a second exit node through a WireGuard VPN such as Proton? (yes/no)", lambda: "no", yes, None),
 ("DISPLAY_ON", "Show the home page on this computer's own screen? (yes/no)", lambda: "yes" if glob.glob("/sys/class/drm/card*-eDP-*") else "no", yes, None),
 ("FAILOVER", "Use the cable first and Wi-Fi as backup? Needs both set up (yes/no)", lambda: "no", yes, None),
 ("IPV6_DNS", "The fe80:: address your router hands out for IPv6 DNS (blank if unsure)", lambda: "", lambda v: not v or ipaddress.IPv6Address(v).is_link_local, "FAILOVER")]
def disks(): return [d["name"] for d in json.loads(out("lsblk", "-J", "-d", "-o", "NAME,TYPE,RM") or '{"blockdevices":[]}')["blockdevices"] if d["type"] == "disk" and not d["rm"] and not d["name"].startswith(("zram", "loop"))]
def load():
    d = {}
    for l in read(FILE).splitlines():
        m = re.fullmatch(r'([A-Z0-9_]+)="([^"]*)"', l)
        if m: d[m[1]] = m[2]
    if d:   # settings from an earlier version don't have the newer questions: off until setup.sh is run again
        for k in ASK: d.setdefault(k[0], "")
    return d
have = load()
def good(check, v):
    try: return '"' not in v and "\n" not in v and bool(check(v))
    except (ValueError, KeyError): return False
def together(d):
    """Problems that only show when answers are compared."""
    p = []
    lan = ipaddress.ip_network(d["LAN_IP"] + "/24", strict=False)
    if ipaddress.ip_address(d["ROUTER_IP"]) not in lan: p.append("The router and this server must share the first three numbers of their address")
    if d["LAN_IP"] == d["ROUTER_IP"]: p.append("LAN_IP is the router's address")
    if lan.overlaps(ipaddress.ip_network("172.16.0.0/12")): p.append("Home networks from 172.16 to 172.31 clash with Docker. Change the router's range first")
    if len([x for x in d["WIFI_UNITS"].split(",") if x]) > 4: p.append("The network page has room for 4 Wi-Fi units")
    return p
def ask(args):
    quick = "--defaults" in args; given = {}
    for a in args:
        if a == "--defaults": continue
        k, eq, v = a.partition("=")
        if not eq or k not in [x[0] for x in ASK]: sys.exit(f"Unknown setting: {k}. Choose from: " + " ".join(x[0] for x in ASK))
        given[k] = v.strip()
    d = {}
    for k, q, default, check, needs in ASK:
        if needs and d.get(needs, "") in ("", "no"): d[k] = ""; continue
        cur = given.get(k, have.get(k) or default())
        if k in given or quick:
            if k in ("CAMERA_MAC", "PRINTER_MAC", "WIFI_UNITS"): cur = re.sub(MAC, lambda m: m[0].lower(), cur, flags=re.I)
            if not good(check, cur): sys.exit(f"{k} is missing or not valid: '{cur}'. {q}")
            d[k] = cur; continue
        while True:
            v = input(f"{q}{f' [{cur}]' if cur else ''}: ").strip() or cur
            if v.lower() in ("y", "n", "yes", "no"): v = {"y": "yes", "n": "no"}.get(v.lower(), v.lower())
            if k in ("CAMERA_MAC", "PRINTER_MAC", "WIFI_UNITS"): v = re.sub(MAC, lambda m: m[0].lower(), v, flags=re.I)
            if good(check, v): d[k] = v; break
            print("  That doesn't look right, try again.")
    bad = together(d)
    if bad: sys.exit("Not saved:\n  " + "\n  ".join(bad))
    with open(FILE + ".new", "w") as f: f.write("# Written by setup.sh. No passwords belong here.\n" + "".join(f'{k}="{v}"\n' for k, v in d.items()))
    os.replace(FILE + ".new", FILE)
    if os.geteuid() == 0 and os.environ.get("SUDO_UID"): os.chown(FILE, int(os.environ["SUDO_UID"]), int(os.environ["SUDO_GID"]))
    print(f"Saved in {FILE}. Next: sudo ./install.sh status")

# ---- values worked out from this computer, never asked ----
def nic(kind):
    ns = [os.path.basename(os.path.dirname(p)) for p in sorted(glob.glob("/sys/class/net/*/device"))]
    return next((n for n in ns if n.startswith("wl") == (kind == "wifi") and n.startswith(("wl", "en", "eth"))), "none")
def tail():
    try: s = json.loads(out("tailscale", "status", "--json"))["Self"]; return s["DNSName"].rstrip("."), next(i for i in s["TailscaleIPs"] if ":" not in i)
    except (ValueError, KeyError, TypeError, StopIteration): return "", ""
def touch():
    for e in sorted(glob.glob("/dev/input/event*")):
        p = out("udevadm", "info", "-q", "property", e)
        if "ID_INPUT_TOUCHSCREEN=1" in p and (m := re.search(r"(?m)^ID_PATH=(\S+)$", p)): return m[1]
    return "none"
def uid(n):
    try: return str(pwd.getpwnam(n).pw_uid)
    except KeyError: return ""
def value(k):
    s = have
    if k == "LAN_NET": return s["LAN_IP"].rsplit(".", 1)[0] + ".0/24"
    if k == "OWNER_UID": return str(pwd.getpwnam(s["OWNER"]).pw_uid)
    if k == "OWNER_GID": return str(pwd.getpwnam(s["OWNER"]).pw_gid)
    if k == "NAME_UPPER": return s["NAME"].upper()
    if k in ("TS_HOST", "TS_IP"): return tail()[k == "TS_IP"]
    if k == "ROUTER_HTTPS": return "yes" if s["ROUTER_URL"].startswith("https") else "no"
    if k == "GPU": return "yes" if glob.glob("/dev/dri/renderD*") and os.path.isdir("/dev/dri/by-path") else "no"
    if k == "RENDER_GID": return str(os.stat(sorted(glob.glob("/dev/dri/renderD*"))[0]).st_gid)
    if k == "WIFI_IF": return nic("wifi")
    if k == "WIFI_MAC": return read(f"/sys/class/net/{nic('wifi')}/address")
    if k == "CABLE_IF": return nic("cable")
    if k == "TOUCH_PATH": return touch()
    if k == "SCREEN_UID": return uid("homescreen")
    if k == "SOUND_CARD":
        ids = re.findall(r"(?m)^\s*\d+ \[(\w+)", read("/proc/asound/cards")); return next((i for i in ids if "HDMI" not in i.upper()), ids[0] if ids else "none")
    if k == "NET_PAGE": return "/speedtest" if s["SPEED"] == "yes" else "/uptime"
    if k == "OFF_TILES": return json.dumps([t for t, f in (("cameras", "CAMERA"), ("vpn", "VPN"), ("storage", "DATA_DRIVE"), ("screen", "DISPLAY_ON"), ("speed", "SPEED"), ("games", "GAMES"), ("print", "PRINTER"), ("assistant", "ASSISTANT")) if s[f] != "yes"])
    return s[k]
def fill(t, where):
    keep, res = [True], []
    for l in t.split("\n"):
        m = re.fullmatch(r"\s*#@(if (!?)([A-Z0-9_]+)|end)", l)
        if m and m[1] == "end": keep.pop(); continue
        if m: keep.append((value(m[3]) not in ("", "no")) != bool(m[2])); continue
        if all(keep): res.append(l)
    def one(m):
        try: v = value(m[1])
        except KeyError: v = ""
        if not v: sys.exit(f"{where}: no value for {m[1]} yet")
        return v
    return re.sub(r"@@([A-Z0-9_]+)@@", one, "\n".join(res))
def put(path, mode):
    raw = open(f"{ROOT}/files/{path}", "rb").read()
    try: data = fill(raw.decode(), path).encode()
    except UnicodeDecodeError: data = raw   # pictures and the font
    dst = "/" + fill(path, path); mode = int(mode, 8)
    try: same = open(dst, "rb").read() == data and os.stat(dst).st_mode & 0o777 == mode
    except OSError: same = False
    if same: return
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    if os.path.exists(dst) and not os.path.exists(dst + ".before-kit") and path.startswith(("etc/samba", "etc/smartd")): os.replace(dst, dst + ".before-kit")
    fd = os.open(dst + ".kit-new", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, mode)
    with os.fdopen(fd, "wb") as f: f.write(data)
    os.chmod(dst + ".kit-new", mode)
    if os.path.isfile(dst):   # keep the same file, because Docker follows the file itself and not its name
        with open(dst, "wb") as f: f.write(data)
        os.chmod(dst, mode); os.unlink(dst + ".kit-new")
    else: os.replace(dst + ".kit-new", dst)
    print(dst)
def disk_id(mount):
    dev = out("findmnt", "-n", "-o", "SOURCE", mount).strip().split("[")[0]
    names = [l.split()[0] for l in out("lsblk", "-s", "-l", "-n", "-o", "NAME,TYPE", dev).splitlines() if l.split()[1:] == ["disk"]]
    return next((w for n in names for w in (read(f"/sys/block/{n}/device/wwid"), read(f"/sys/block/{n}/wwid")) if w), None)
def netmap():
    decos = []
    for i, x in enumerate(x for x in have["WIFI_UNITS"].split(",") if x):
        n, m = x.rsplit("=", 1); decos.append({"id": f"deco{i + 1}", "name": n, "short": n.split()[0], "note": "Wi-Fi", "mac": m, "quiet": True})
    d = {"router": have["ROUTER_IP"], "decos": decos, "drives": [{"id": "system", "name": "System drive", "wwid": disk_id("/"), "mount": "/"}]}
    if have["CAMERA"] == "yes": d["camera"] = {"id": "camera", "name": "CCTV camera", "mac": have["CAMERA_MAC"]}
    if have["DATA_DRIVE"] == "yes": d["drives"].insert(0, {"id": "data", "name": "Data drive", "wwid": disk_id("/srv/data"), "mount": "/srv/data"})
    if have["PRINTER"] == "yes":
        d["printer"] = {"id": "printer", "name": "Printer", "mac": have["PRINTER_MAC"]}
        note("/etc/home-print.json", {"mac": have["PRINTER_MAC"], "net": have["LAN_IP"].rsplit(".", 1)[0], "ip": ""})
    if note("/etc/home-map.json", d): print("changed")
def note(p, d):
    t = json.dumps(d, indent=1) + "\n"
    if read(p) + "\n" == t: return False
    with open(p, "w") as f: f.write(t)
    os.chmod(p, 0o644); return True
if __name__ == "__main__":
    c, a = (sys.argv[1:2] or [""])[0], sys.argv[2:]
    if c == "ask":
        try: ask(a)
        except (KeyboardInterrupt, EOFError): sys.exit("\nStopped, nothing saved")
    elif not have: sys.exit("No settings yet. Run ./setup.sh first")
    elif c == "get": print(value(a[0]))
    elif c == "put": put(a[0], a[1])
    elif c == "map": netmap()
    elif c == "show": print(fill(open(f"{ROOT}/{a[0]}").read(), a[0]), end="")
    else: sys.exit(__doc__)
