# Tailscale settings

These are done by a person, at [login.tailscale.com/admin](https://login.tailscale.com/admin). Turn on two-step sign-in for the account you use, because it controls access to your server.

## While installing
1. **DNS:** turn on **MagicDNS** and **HTTPS Certificates**.
2. **Machines, your server:** open the `…` menu.
   - **Edit route settings:** tick the route to the server's address and **Use as exit node**.
   - **Disable key expiry.**
3. **DNS, Nameservers:** add a custom nameserver with the server's Tailscale address (`100.…`) and turn on **Override DNS servers**. Your devices then block ads away from home too. If the server is off, remove it again.

## Access rules, if you share with others
Without rules, everybody in your network can reach everything. The kit prepared rules with your server's address:

```
sudo cat /etc/homeserver-kit/tailscale-policy.hujson
```

1. Copy the current rules somewhere first, so you can go back.
2. In **Access controls**, paste the prepared text and save.
3. In **Machines**, give the server the tag `tag:home`, and the VPN node `vpn`, if you have it, `tag:vpn`. **Do this directly after saving**, because the exit nodes for others depend on it.
4. Invite people under **Users**, and add their email to **one** group:

| Group | Home page, films, cameras | Internet through your home | Internet through the VPN |
|---|---|---|---|
| `local-only` | Yes | No | No |
| `server-only` | Yes | Yes | No |
| `vpn-only` | No | No | Yes |
| `full` | Yes | Yes | Yes |

You, the owner, can reach everything. Rules add up, so somebody in two groups gets both. Test with the other person's device before relying on it.

**Websites of your own** (`SITES`) use port 9000. If you pasted the rules before turning them on, look at `sudo cat /etc/homeserver-kit/tailscale-policy.hujson` again and add `9000` where `443` is.

An **exit node** carries all internet traffic of a device. Opening the home page doesn't need one.
