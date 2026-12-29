#!/usr/bin/env bash
#start the VM and provide browser-based access.

set -euo pipefail
cd "$(dirname "$0")/.."  
qemu-system-x86_64 \
    -accel kvm \
    -m 1024 \
    -smp 2 \
    -display none \
    -vnc 127.0.0.1:12 \
    -drive file=${1:-build-chainvault-basic/chainvault_basic.qcow2},if=virtio,format=qcow2 \
    -snapshot \
    -nic none &

trap 'kill $!' EXIT

websockify --web /usr/share/novnc 127.0.0.1:6080 127.0.0.1:5912