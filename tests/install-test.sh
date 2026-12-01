#!/usr/bin/env bash
# Install the Fedora-Pop live ISO to a virtual disk, then boot it independently.
# Direct kernel boot (kernel+initrd from the ISO) + inst.ks served over QEMU
# user-mode networking. The ISO is attached as -cdrom so the initrd can find the
# live squashfs (root=live:CDLABEL=...).
set -u
ISO="$(readlink -f "${1:-build/Fedora-Pop-45.iso}")"
DISK="${DISK:-$HOME/fp-test.qcow2}"
KS="${KS:-/tmp/ks.cfg}"
WAIT="${WAIT:-900}"
OUT="/tmp/install-test"
VMLINUZ=/tmp/vmlinuz0
INITRD=/tmp/initrd0.img
rm -rf "$OUT"; mkdir -p "$OUT"

# Always extract fresh kernel/initrd from the ISO under test.
xorriso -osirrox on -indev "$ISO" -extract /isolinux/vmlinuz0 "$VMLINUZ" >/dev/null 2>&1
xorriso -osirrox on -indev "$ISO" -extract /isolinux/initrd0.img "$INITRD" >/dev/null 2>&1
qemu-img create -f qcow2 "$DISK" 64G >/dev/null

( cd /tmp && python3 -m http.server 8000 >/dev/null 2>&1 ) & HTTP=$!
sleep 1

echo ">> Installing to $DISK (inst.ks over http://10.0.2.2:8000/ks.cfg)"
qemu-system-x86_64 -machine q35,accel=kvm -cpu max -m 4096 -smp 4 \
    -kernel "$VMLINUZ" -initrd "$INITRD" \
    -append "root=live:CDLABEL=Fedora-Pop-45 rootfstype=auto ro rd.live.image rd.luks=0 rd.md=0 rd.dm=0 ip=dhcp inst.ks=http://10.0.2.2:8000/ks.cfg inst.text console=ttyS0" \
    -cdrom "$ISO" \
    -drive file="$DISK",format=qcow2,if=virtio \
    -netdev user,id=n0 -device virtio-net-pci,netdev=n0 \
    -display none -serial file:"$OUT/install.log" \
    -monitor unix:"$OUT/mon.sock",server,nowait & QPID=$!

for _ in $(seq 1 "$WAIT"); do
    sleep 1
    grep -qiE 'Installation complete|Rebooting|Failed to|error:' "$OUT/install.log" 2>/dev/null && break
done
sleep 5
kill "$QPID" 2>/dev/null; wait "$QPID" 2>/dev/null
kill "$HTTP" 2>/dev/null

echo ">> Install serial tail:"; tail -n 10 "$OUT/install.log" 2>/dev/null
DSIZE=$(du -m "$DISK" | cut -f1)
echo ">> Disk size: ${DSIZE}M"

echo ">> Booting installed system (no ISO)..."
qemu-system-x86_64 -machine q35,accel=kvm -cpu max -m 4096 -smp 4 \
    -drive file="$DISK",format=qcow2,if=virtio -boot order=c \
    -device virtio-vga -display none \
    -netdev user,id=n0 -device virtio-net-pci,netdev=n0 \
    -serial file:"$OUT/installed.log" \
    -monitor unix:"$OUT/inst2.sock",server,nowait & IPID=$!
sleep 75
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$OUT/inst2.sock');time.sleep(.3);s.sendall(b'screendump $OUT/installed.ppm\n');time.sleep(1);s.close()" 2>/dev/null || true
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$OUT/inst2.sock');time.sleep(.3);s.sendall(b'quit\n');time.sleep(1);s.close()" 2>/dev/null || true
sleep 2; kill "$IPID" 2>/dev/null; wait "$IPID" 2>/dev/null
ICOL=$(convert "$OUT/installed.ppm" -format '%k' info: 2>/dev/null || echo 0)
echo ">> Installed screenshot colors: $ICOL"
echo ">> Installed serial tail:"; tail -n 6 "$OUT/installed.log" 2>/dev/null
if [ "$DSIZE" -gt 1000 ] && [ "${ICOL:-0}" -gt 1000 ]; then echo ">> RESULT: INSTALL+BOOT PASS"; else echo ">> RESULT: FAIL (disk=${DSIZE}M colors=${ICOL})"; fi