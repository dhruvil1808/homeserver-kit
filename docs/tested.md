# What was tested

The kit was made from a home server in daily use, then installed from nothing on a fresh Debian 13 virtual machine (ARM, 2.5 GB of memory), with a pretend router, phone and camera on a separate network.

## Worked on the test machine
- Setup, including wrong answers, and all steps except the ones below
- The data drive: refusing the system drive and a mistyped name, encrypting, the recovery key
- Encrypted swap, and everything starting again by itself after a restart
- The firewall undoing itself when nobody confirms it, and the apps' own ports being closed to the home network
- The person-only steps refusing to run without a real terminal
- Running every step a second time, and removing the kit again
- The first backup, the home page on the computer's own screen, and `install.sh check`

## Only used on the original server, not tested with the kit
- Tailscale after signing in: certificate, exit node, access rules. The test used a stand-in after the sign-in link
- The VPN exit node, which needs a paid account
- A real camera's picture
- The security chip (TPM). The test machine had none, so it used the key file instead
- Cable with Wi-Fi backup, and laptop features: lid, folding, turning, touch, brightness and sound
- An ordinary Intel or AMD computer. The original server is one, but the kit's installer ran on ARM

The original server has also restarted for real with its drive, swap and camera password locked by the security chip, and everything opened by itself.

If you try one of these, a report of what happened helps others.
