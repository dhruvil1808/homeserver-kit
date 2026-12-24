# What was tested

The kit was made from a home server in daily use. Each version was installed from nothing on a fresh Debian 13 virtual machine (ARM, 3 GB of memory or less), with a pretend router, phone and camera on a separate network.

## Worked with this version
- Setup, and all steps except the ones below. Then every step a second time
- Everything starting again by itself after a restart, with the encrypted data drive
- The home, System, Network and Logs pages in Chrome and in Safari's engine, with all optional parts and with none
- Safe mode: the server and an app lost the internet, the pages and films still opened from the pretend phone, and all came back afterwards
- The log and refresh times refusing without the password, and the test passwords not appearing in the log
- Adding and removing a VPN country, with a made-up file
- The firewall: only the five intended ports open to the home network
- A backup, the home page on the computer's own screen, and `install.sh check`

## Worked with the first version, not repeated
- Wrong answers in setup, refusing the system drive and a mistyped name, encrypted swap
- The firewall undoing itself when nobody confirms it
- The person-only steps refusing to run without a real terminal
- Removing the kit. `tools/uninstall.sh` now also removes safe mode and the Logs service, and that part is untested

Updating a server from the first version to this one wasn't tested either.

## Only used on the original server, not tested with the kit
- Tailscale after signing in: certificate, exit node, access rules. The test used a stand-in after the sign-in link
- The VPN exit node, which needs a paid account
- A real camera's picture
- The security chip (TPM). The test machine had none, so it used the key file instead
- Cable with Wi-Fi backup, and laptop features: lid, folding, turning, touch, brightness and sound
- An ordinary Intel or AMD computer. The original server is one, but the kit's installer ran on ARM

The original server has also restarted for real with its drive, swap and camera password locked by the security chip, and everything opened by itself.

If you try one of these, a report of what happened helps others.
