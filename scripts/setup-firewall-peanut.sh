#!/bin/bash
# Turn on the firewall for peanut: refuse incoming connections except the ones
# listed in FIREWALL.md, and only from the home network or Tailscale.
# Undo: sudo ufw disable
#
# Not part of master-install.sh: these rules describe one machine. Elsewhere
# they could lock out SSH or containers.
set -e

EXPECTED_HOST="peanut-the-computer"
LAN="192.168.8.0/24"

if [ "$(hostname)" != "$EXPECTED_HOST" ]; then
    echo "[setup-firewall] These rules are only for $EXPECTED_HOST; this is $(hostname). Nothing changed." >&2
    exit 1
fi

if ! command -v ufw > /dev/null; then
    echo "[setup-firewall] ufw is missing; run: sudo apt install ufw" >&2
    exit 1
fi

sudo ufw default deny incoming
sudo ufw default allow outgoing

# ufw skips rules that already exist, so this is safe to run again.
allow() { # port(s) protocol comment, home network only
    sudo ufw allow from "$LAN" to any port "$1" proto "$2" comment "$3 (home network)"
}
allow_tailscale() {
    sudo ufw allow in on tailscale0 to any port "$1" proto "$2" comment "$3 (Tailscale)"
}

# Sunshine: pairing and app list, stream setup; then video, control, audio.
# Its settings page (47990) stays closed: open it on peanut itself.
allow           47984,47989,48010 tcp "Sunshine"
allow           47998:48000       udp "Sunshine stream"
allow_tailscale 47984,47989,48010 tcp "Sunshine"
allow_tailscale 47998:48000       udp "Sunshine stream"

allow           3773 tcp "T3 Code"
allow_tailscale 3773 tcp "T3 Code"

allow 4380  tcp "shanekunz.com draft"
allow 53317 tcp "LocalSend"
allow 53317 udp "LocalSend discovery"

sudo ufw --force enable
sudo ufw status verbose
echo "[setup-firewall] On, now and after restarts. Undo: sudo ufw disable"
