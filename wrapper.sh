#!/bin/bash
set -euo pipefail

fail () {
    echo "$1">&2
    exit 1
}

[ "$(id -u)" -eq 0 ] || fail "needs to be run as root"

[ -e /dev/kvm ] || fail "kvm not found"
grep -qw avx /proc/cpuinfo || fail "avx not found"

for tool in packer qemu-system-x86_64 qemu-img virsh openssl; do
    command -v "$tool" >/dev/null || fail "not found $tool"
done

echo "All tools are present"

[ $# -ge 1 ] || fail "usage: sudo ./wrapper.sh <main directory>"

VM_NAME=chainvault-team
IMG_DIR=/var/lib/libvirt/images
MAIN_DIR=$1
CHAIN_DIR=$MAIN_DIR/chainvault
KALI_DIR=$MAIN_DIR/kali
KALI_NAME=chainvault-kali
SHARED_DIR=$MAIN_DIR/shared
[ ! -e "$CHAIN_DIR" ] || fail "chain directory already exists"
virsh dominfo "$KALI_NAME" >/dev/null 2>&1 && fail "kali exists"
virsh dominfo "$VM_NAME" >/dev/null 2>&1 && fail "VM exists"
mkdir -p "$MAIN_DIR"
[ -f files/ca/suasploitable_ca.crt ] || (cd files/ca && bash ca.sh)
[ -f files/ca/suasploitable_ca.crt ] || fail "ca certificate not found"
[ -n "$(packer plugins installed)" ] || packer plugins install github.com/hashicorp/qemu

packer build -var output_directory="$CHAIN_DIR" chainvault.pkr.hcl

if [ ! -f build-kali/kali_base.qcow2 ]; then
    echo "kali base not found"
    packer build kali.pkr.hcl
fi
mkdir -p "$KALI_DIR"


if ! virsh net-info chainvaultteam >/dev/null 2>&1; then
    virsh net-define network/chainvaultteam.xml
fi  

state=$(virsh net-info chainvaultteam | awk '/Active:/ {print $2}')
[ "$state" = "yes" ] || virsh net-start chainvaultteam
cp "$CHAIN_DIR/chainvault_basic.qcow2" "$IMG_DIR/$VM_NAME-base.qcow2"
qemu-img create -f qcow2 -F qcow2 -b "$IMG_DIR/$VM_NAME-base.qcow2" "$IMG_DIR/$VM_NAME.qcow2"
mkdir -p "$SHARED_DIR"
cp build-kali/kali_base.qcow2 "$IMG_DIR/$KALI_NAME-base.qcow2"
qemu-img create -f qcow2 -F qcow2 -b "$IMG_DIR/$KALI_NAME-base.qcow2" "$IMG_DIR/$KALI_NAME.qcow2"
cat > "$CHAIN_DIR/vm.xml" <<EOF
<domain type="kvm">
  <name>$VM_NAME</name>
  <memory unit="KiB">2097152</memory>
  <currentMemory unit="KiB">2097152</currentMemory>
  <vcpu placement="static">1</vcpu>
  <os>
    <type arch="x86_64" machine="pc-q35-9.1">hvm</type>
    <boot dev="hd"/>
    <bootmenu enable="no"/>
  </os>
  <features>
    <acpi/>
    <apic/>
    <pae/>
  </features>
  <cpu mode="host-passthrough" check="none" migratable="on"/>
  <clock offset="utc"/>
  <on_poweroff>destroy</on_poweroff>
  <on_reboot>restart</on_reboot>
  <on_crash>destroy</on_crash>
  <devices>
    <emulator>/usr/bin/qemu-system-x86_64</emulator>
    <disk type="file" device="disk">
      <driver name="qemu" type="qcow2"/>
      <source file="$IMG_DIR/$VM_NAME.qcow2"/>
      <target dev="vda" bus="virtio"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x05" function="0x0"/>
    </disk>
    <controller type="pci" index="0" model="pcie-root"/>
    <controller type="pci" index="1" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="1" port="0x10"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x0" multifunction="on"/>
    </controller>
    <controller type="pci" index="2" model="pcie-to-pci-bridge">
      <model name="pcie-pci-bridge"/>
      <address type="pci" domain="0x0000" bus="0x01" slot="0x00" function="0x0"/>
    </controller>
    <controller type="pci" index="3" model="pci-bridge">
      <model name="pci-bridge"/>
      <target chassisNr="3"/>
      <address type="pci" domain="0x0000" bus="0x02" slot="0x01" function="0x0"/>
    </controller>
    <controller type="pci" index="4" model="pci-bridge">
      <model name="pci-bridge"/>
      <target chassisNr="4"/>
      <address type="pci" domain="0x0000" bus="0x02" slot="0x02" function="0x0"/>
    </controller>
    <controller type="pci" index="5" model="pci-bridge">
      <model name="pci-bridge"/>
      <target chassisNr="5"/>
      <address type="pci" domain="0x0000" bus="0x02" slot="0x03" function="0x0"/>
    </controller>
    <controller type="pci" index="6" model="pci-bridge">
      <model name="pci-bridge"/>
      <target chassisNr="6"/>
      <address type="pci" domain="0x0000" bus="0x02" slot="0x04" function="0x0"/>
    </controller>
    <controller type="pci" index="7" model="pci-bridge">
      <model name="pci-bridge"/>
      <target chassisNr="7"/>
      <address type="pci" domain="0x0000" bus="0x02" slot="0x05" function="0x0"/>
    </controller>
    <controller type="pci" index="8" model="pci-bridge">
      <model name="pci-bridge"/>
      <target chassisNr="8"/>
      <address type="pci" domain="0x0000" bus="0x02" slot="0x06" function="0x0"/>
    </controller>
    <controller type="pci" index="9" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="9" port="0x11"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x1"/>
    </controller>
    <controller type="pci" index="10" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="10" port="0x12"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x2"/>
    </controller>
    <controller type="usb" index="0" model="qemu-xhci" ports="15">
      <address type="pci" domain="0x0000" bus="0x09" slot="0x00" function="0x0"/>
    </controller>
    <controller type="sata" index="0">
      <address type="pci" domain="0x0000" bus="0x00" slot="0x1f" function="0x2"/>
    </controller>
    <interface type="network">
      <source network="chainvaultteam"/>
      <model type="virtio"/>
      <driver iommu="off"/>
      <link state="up"/>
      <alias name="ua-net-0"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x04" function="0x0"/>
    </interface>
    <serial type="pty">
      <target type="isa-serial" port="0">
        <model name="isa-serial"/>
      </target>
    </serial>
    <console type="pty">
      <target type="serial" port="0"/>
    </console>
    <input type="mouse" bus="ps2"/>
    <input type="keyboard" bus="ps2"/>
    <graphics type="vnc" port="-1" autoport="yes">
      <listen type="address"/>
    </graphics>
    <video>
      <model type="cirrus" vram="16384" heads="1" primary="yes"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x01" function="0x0"/>
    </video>
    <memballoon model="virtio">
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x0"/>
    </memballoon>
  </devices>
</domain>
EOF

virsh define "$CHAIN_DIR/vm.xml"
virsh start "$VM_NAME"

ADDRESS=""
for i in $(seq 1 60); do
    ADDRESS=$(virsh domifaddr "$VM_NAME" | awk '/ipv4/ {print $4}' | cut -d/ -f1 || true)
    [ -n "$ADDRESS" ] && break
    sleep 2
done
[ -n "$ADDRESS" ] || fail "didn't get an IP address"
echo "Address of VM : $ADDRESS"

# Create Kali machine
cat > "$KALI_DIR/vm.xml" << EOF
<domain type="kvm">
  <name>$KALI_NAME</name>
  <metadata>
    <libosinfo:libosinfo xmlns:libosinfo="http://libosinfo.org/xmlns/libvirt/domain/1.0">
      <libosinfo:os id="http://libosinfo.org/linux/2020"/>
    </libosinfo:libosinfo>
  </metadata>
  <memory unit="MiB">3072</memory>
  <currentMemory unit="MiB">3072</currentMemory>
  <vcpu placement="static">1</vcpu>
  <os>
    <type arch="x86_64" machine="pc-q35-9.1">hvm</type>
    <boot dev="hd"/>
  </os>
  <features>
    <acpi/>
    <apic/>
  </features>
  <cpu mode="host-passthrough" check="none" migratable="on"/>
  <clock offset="utc">
    <timer name="rtc" tickpolicy="catchup"/>
    <timer name="pit" tickpolicy="delay"/>
  </clock>
  <on_poweroff>destroy</on_poweroff>
  <on_reboot>restart</on_reboot>
  <on_crash>destroy</on_crash>
  <pm>
    <suspend-to-mem enabled="no"/>
    <suspend-to-disk enabled="no"/>
  </pm>
  <devices>
    <emulator>/usr/bin/qemu-system-x86_64</emulator>
    <disk type="file" device="cdrom">
      <driver name="qemu" type="raw"/>
      <target dev="sda" bus="sata"/>
      <readonly/>
      <address type="drive" controller="0" bus="0" target="0" unit="0"/>
    </disk>
    <disk type="file" device="disk">
      <driver name="qemu" type="qcow2"/>
      <source file="$IMG_DIR/$KALI_NAME.qcow2"/>
      <target dev="sdb" bus="sata"/>
      <address type="drive" controller="0" bus="0" target="0" unit="1"/>
    </disk>
    <controller type="usb" index="0" model="qemu-xhci" ports="15">
      <address type="pci" domain="0x0000" bus="0x02" slot="0x00" function="0x0"/>
    </controller>
    <controller type="pci" index="0" model="pcie-root"/>
    <controller type="pci" index="1" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="1" port="0x10"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x0" multifunction="on"/>
    </controller>
    <controller type="pci" index="2" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="2" port="0x11"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x1"/>
    </controller>
    <controller type="pci" index="3" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="3" port="0x12"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x2"/>
    </controller>
    <controller type="pci" index="4" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="4" port="0x13"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x3"/>
    </controller>
    <controller type="pci" index="5" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="5" port="0x14"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x4"/>
    </controller>
    <controller type="pci" index="6" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="6" port="0x15"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x5"/>
    </controller>
    <controller type="pci" index="7" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="7" port="0x16"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x6"/>
    </controller>
    <controller type="pci" index="8" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="8" port="0x17"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x02" function="0x7"/>
    </controller>
    <controller type="pci" index="9" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="9" port="0x18"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x0" multifunction="on"/>
    </controller>
    <controller type="pci" index="10" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="10" port="0x19"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x1"/>
    </controller>
    <controller type="pci" index="11" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="11" port="0x1a"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x2"/>
    </controller>
    <controller type="pci" index="12" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="12" port="0x1b"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x3"/>
    </controller>
    <controller type="pci" index="13" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="13" port="0x1c"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x4"/>
    </controller>
    <controller type="pci" index="14" model="pcie-root-port">
      <model name="pcie-root-port"/>
      <target chassis="14" port="0x1d"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x03" function="0x5"/>
    </controller>
    <controller type="scsi" index="0" model="virtio-scsi">
      <address type="pci" domain="0x0000" bus="0x03" slot="0x00" function="0x0"/>
    </controller>
    <controller type="sata" index="0">
      <address type="pci" domain="0x0000" bus="0x00" slot="0x1f" function="0x2"/>
    </controller>
    <controller type="virtio-serial" index="0">
      <address type="pci" domain="0x0000" bus="0x04" slot="0x00" function="0x0"/>
    </controller>
    <filesystem type="mount" accessmode="passthrough">
      <source dir="$SHARED_DIR"/>
      <target dir="share"/>
      <readonly/>
      <address type="pci" domain="0x0000" bus="0x07" slot="0x00" function="0x0"/>
    </filesystem>
    <interface type="network">
      <source network="chainvaultteam"/>
      <model type="virtio"/>
      <address type="pci" domain="0x0000" bus="0x01" slot="0x00" function="0x0"/>
    </interface>
    <serial type="pty">
      <target type="isa-serial" port="0">
        <model name="isa-serial"/>
      </target>
    </serial>
    <console type="pty">
      <target type="serial" port="0"/>
    </console>
    <channel type="unix">
      <target type="virtio" name="org.qemu.guest_agent.0"/>
      <address type="virtio-serial" controller="0" bus="0" port="1"/>
    </channel>
    <input type="tablet" bus="usb">
      <address type="usb" bus="0" port="1"/>
    </input>
    <input type="mouse" bus="ps2"/>
    <input type="keyboard" bus="ps2"/>
    <graphics type="vnc" port="-1" autoport="yes">
      <listen type="address"/>
    </graphics>
    <video>
      <model type="virtio" heads="1" primary="yes"/>
      <address type="pci" domain="0x0000" bus="0x00" slot="0x01" function="0x0"/>
    </video>
    <memballoon model="virtio">
      <address type="pci" domain="0x0000" bus="0x05" slot="0x00" function="0x0"/>
    </memballoon>
    <rng model="virtio">
      <backend model="random">/dev/urandom</backend>
      <address type="pci" domain="0x0000" bus="0x06" slot="0x00" function="0x0"/>
    </rng>
  </devices>
</domain>
EOF

virsh define "$KALI_DIR/vm.xml"
virsh start "$KALI_NAME"