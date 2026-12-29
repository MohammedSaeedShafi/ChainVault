#!/usr/bin/env bash
#start the VM and provide browser-based access.

set -euo pipefail
cd "$(dirname "$0")/.."  
mkdir -p /tmp/vm-share
qemu-system-x86_64 \
    -accel kvm \
    -m 4096 \
    -smp 2 \
    -display none \
    -vnc 127.0.0.1:12 \
    -drive file=${1:-build-chainvault-basic/chainvault_basic.qcow2},if=virtio,format=qcow2 \
    -snapshot \
    -virtfs local,path=/tmp/vm-share,mount_tag=share,security_model=none,readonly=on \
    -nic none &

trap 'kill $!' EXIT

websockify --web /usr/share/novnc 127.0.0.1:6080 127.0.0.1:5912