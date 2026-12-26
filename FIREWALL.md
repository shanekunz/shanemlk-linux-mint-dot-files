# Peanut's Firewall

Undo everything here: `sudo ufw disable` (turn it back on: `sudo ufw enable`).

`scripts/setup-firewall-peanut.sh` refuses every incoming connection to peanut
except the ones below and ufw's built-in basics (ping, DHCP replies, local device
discovery). Run it by hand, once per install; it is safe to repeat.
It is not in `master-install.sh`, and it stops on any other machine, because
these rules could lock out SSH or containers elsewhere. Outgoing connections are
not restricted, so SSH from peanut, printing, tunnels, and updates need no rule.
Bluetooth does not go through this firewall.

"Home network" is `192.168.8.0/24`. If the router's address range changes, update
`LAN` in the script and run it again. Running it again never removes a rule: after
changing or dropping one, find the old one with `sudo ufw status numbered` and
remove it with `sudo ufw delete <number>`.

## What listens on peanut

Checked on December 25, 2026 with `sudo ss -tulpn`.

| Port | Program | Who needs it | Firewall |
| --- | --- | --- | --- |
| 47984, 47989, 48010 TCP | Sunshine (Flatpak): pairing, app list, stream setup | Moonlight on Shane's Mac and iPhone | Home network, Tailscale |
| 47998-48000 UDP | Sunshine video, control, audio; open only during a stream | Same | Home network, Tailscale |
| 47990 TCP | Sunshine settings and PIN page | Peanut only: `https://localhost:47990` | Closed |
| 3773 TCP | T3 Code (`t3code.service`) | T3 Code on aetherstorm (connected when checked). The phone uses T3 Connect, an outgoing tunnel. Open to the whole home network so other computers can use it; T3 Code requires pairing | Home network, Tailscale |
| 4380 TCP | `shanekunz-site-preview.service`: draft of shanekunz.com, static files only | Shane's phone and laptop on home Wi-Fi | Home network |
| 53317 TCP and UDP | LocalSend, only while it is open | Kept so phones and laptops can send files to peanut; no transfer is planned | Home network |
| 5353 UDP and two random UDP ports | Avahi: finds the printer, announces Sunshine | Home network multicast | Allowed by ufw's built-in rule (5353 multicast only) |
| 41641 UDP | Tailscale, logged out | Nobody now. Tailscale can connect outward without it | Closed while logged out |
| Random UDP | `cloudflared`, two tunnels (dashboard and T3 Connect) | Replies to outgoing connections only | Closed to new connections |
| 4747 TCP | Low Lantern dashboard | Its own Cloudflare tunnel, from peanut itself | Localhost only |
| 631, 53, and random TCP on 127.0.0.x | Printing, DNS, tunnel metrics, development servers | Peanut itself | Localhost only |

No SSH server is installed on peanut. SSH works from peanut to aetherstorm, not
the other way.

## Opening another port

New previews meant for a phone on home Wi-Fi are blocked until opened, including the
ones agents have served on 4391-4395 and 4817. They still work from peanut itself,
so test from another device:

```bash
sudo ufw allow from 192.168.8.0/24 to any port 4391 proto tcp comment 'preview'
sudo ufw delete allow from 192.168.8.0/24 to any port 4391 proto tcp   # when finished
```

`mac-mic.sh` listens on port 8000 and needs the same if it is used on peanut.
Add anything permanent to the script and the table.

## Tailscale

If peanut logs in to Tailscale, Tailscale adds its own rules: they accept all traffic
from the tailnet, including ports marked closed or home network above, and open
41641 UDP. Limit tailnet access in Tailscale's access controls, not here.

## Internet traffic on port 32400

On December 25-26, 2026 the firewall dropped connections from internet addresses to
port 32400, Plex's default. Nothing on peanut uses it. The likely cause is an old
port forward on the router; until that is removed, do not run anything on 32400
with the firewall off.
