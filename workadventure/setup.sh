#!/bin/bash
# Sets up the WorkAdventure + Kali VM integration (powershell_lab map).
#
# Prerequisites (not installed by this script): Docker + docker-compose, git,
# virsh/libvirt with the Kali VM already defined, websockify + noVNC system-wide
# (/usr/share/novnc), internet access, and sudo (for /etc/hosts and virsh).
# VM defaults to "chainvault-kali"; override with KALI_VM_NAME=... if yours differs.
#
# Clones the professor's workadventure/maps repos 

set -euo pipefail

WA_DIR="$(dirname "$0")/upstream"
WORKADVENTURE_REPO="https://github.com/SUASecLab/workadventure.git"
MAPS_REPO="https://github.com/SUASecLab/maps.git"
MAP_NAME="powershell_lab"

mkdir -p "$WA_DIR"
cd "$WA_DIR"

if [[ ! -d workadventure ]]; then
    git clone -b localEnvironment "$WORKADVENTURE_REPO"
fi

if [[ ! -d maps ]]; then
    git clone -b feature/powershell-lab "$MAPS_REPO"
fi

mkdir -p "workadventure/maps/$MAP_NAME"
cp "maps/$MAP_NAME"/* "workadventure/maps/$MAP_NAME/"

cd workadventure
[[ -f .env ]] || cp .env.template .env

docker compose pull
docker compose up -d

echo "Waiting for the messages service to generate protobuf files..."
sleep 45
docker compose restart pusher back

HOSTS_LINE="127.0.0.1 play.workadventure.localhost maps.workadventure.localhost traefik.workadventure.localhost"
if ! grep -qF "play.workadventure.localhost" /etc/hosts; then
    echo "$HOSTS_LINE" | sudo tee -a /etc/hosts
fi

if [[ ! -e /usr/share/novnc/index.html ]]; then
    sudo ln -s /usr/share/novnc/vnc.html /usr/share/novnc/index.html
fi


KALI_VM_NAME="${KALI_VM_NAME:-chainvault-kali}"
sudo virsh net-start chainvaultteam 2>/dev/null || true
sudo virsh start "$KALI_VM_NAME" 2>/dev/null || true

VNC_DISPLAY=$(sudo virsh vncdisplay "$KALI_VM_NAME")
DISPLAY_NUM="${VNC_DISPLAY##*:}"
VNC_PORT=$((5900 + DISPLAY_NUM))

nohup websockify --web /usr/share/novnc 6080 127.0.0.1:"$VNC_PORT" \
    > /tmp/websockify.log 2>&1 &
echo "websockify started in background (PID $!), log: /tmp/websockify.log"

MAP_URL="http://play.workadventure.localhost/_/global/maps.workadventure.localhost/powershell_lab/office_lab.json"
echo "Opening $MAP_URL"
command -v xdg-open >/dev/null && xdg-open "$MAP_URL" || echo "Open this URL manually: $MAP_URL"
