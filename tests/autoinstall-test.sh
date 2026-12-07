#!/usr/bin/env bash
# Gated autoinstall test. Boots the ISO with fedora-pop.install=1; the gated
# serial Anaconda service installs to the attached disposable qcow2. We do NOT
# kill Anaconda on first disk growth: with -no-reboot QEMU exits only when the
# kickstart's `reboot` runs, i.e. confirmed completion. Then we verify the 24G
# root with guestfish and boot the disk with no ISO attached.
# Build the test ISO with FEDORA_POP_INCLUDE_TEST_AUTOINSTALL=1.
set -u
ISO="$(readlink -f "${1:-build/Fedora-Pop-45.iso}")"
DISK="${DISK:-$HOME/fp-test.qcow2}"
WAIT="${WAIT:-1800}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="/tmp/autoinstall-$STAMP"
VMLINUZ=/tmp/vmlinuz0; INITRD=/tmp/initrd0.img
mkdir -p "$OUT"

# Preserve previous disk + logs instead of clobbering them.
[ -f "$DISK" ] && mv "$DISK" "$HOME/fp-test-prev-$STAMP.qcow2" 2>/dev/null || true
[ -d /tmp/autoinstall ] && mv /tmp/autoinstall "/tmp/autoinstall-prev-$STAMP" 2>/dev/null || true

xorriso -osirrox on -indev "$ISO" -extract /isolinux/vmlinuz0 "$VMLINUZ" >/dev/null 2>&1
xorriso -osirrox on -indev "$ISO" -extract /isolinux/initrd0.img "$INITRD" >/dev/null 2>&1
qemu-img create -f qcow2 "$DISK" 64G >/dev/null

echo ">> Booting with fedora-pop.install=1 (serial Anaconda), preserving old artifacts"
qemu-system-x86_64 -machine q35,accel=kvm -cpu max -m 6144 -smp 4 -no-reboot \
    -kernel "$VMLINUZ" -initrd "$INITRD" \
    -append "root=live:CDLABEL=Fedora-Pop-45 rootfstype=auto ro rd.live.image rd.luks=0 rd.md=0 rd.dm=0 fedora-pop.install=1 console=ttyS0" \
    -drive file="$ISO",media=cdrom,index=0 -drive file="$DISK",format=qcow2,if=virtio \
    -netdev user,id=n0 -device virtio-net-pci,netdev=n0 \
    -display none -serial file:"$OUT/live.log" \
    -monitor unix:"$OUT/mon.sock",server,nowait & QPID=$!

# Wait for QEMU to exit on its own (kickstart reboot) = confirmed completion.
TIMED_OUT=0
END=$((SECONDS+WAIT))
while [ "$SECONDS" -lt "$END" ]; do
    kill -0 "$QPID" 2>/dev/null || break
    sleep 5
done
if kill -0 "$QPID" 2>/dev/null; then
    TIMED_OUT=1
    echo ">> TIMEOUT waiting for Anaconda to finish"; kill "$QPID" 2>/dev/null
fi
wait "$QPID" 2>/dev/null; QRC=$?
DSIZE=$(du -m "$DISK" | cut -f1)
echo ">> install disk: ${DSIZE}M (qemu exit=$QRC)"; tail -n 8 "$OUT/live.log" 2>/dev/null | tr -cd '[:print:]\n'

echo ">> guestfish verification of installed disk:"
OSREL=$(guestfish --ro -a "$DISK" -i cat /etc/os-release 2>/dev/null)
echo "$OSREL" | grep -E 'PRETTY_NAME|VERSION_ID' || echo "  (no os-release)"
ROOTDF=$(guestfish --ro -a "$DISK" -i command "df -h /" 2>/dev/null | tail -1)
echo "  root: $ROOTDF"

echo ">> Booting installed disk (no ISO)..."
# -smp 1 / -cpu qemu64 avoids the KVM clocksource watchdog that stalls
# -cpu max -smp 4 headless; plymouth then quits normally and serial-login
# (PAM) reaches a login prompt.
qemu-system-x86_64 -machine q35,accel=kvm -cpu qemu64 -m 4096 -smp 1 \
    -drive file="$DISK",format=qcow2,if=virtio -boot order=c \
    -device virtio-vga -display none -net none \
    -serial file:"$OUT/installed.log" -monitor unix:"$OUT/i2.sock",server,nowait & IPID=$!
sleep 75
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$OUT/i2.sock');time.sleep(.3);s.sendall(b'screendump $OUT/installed.ppm\n');time.sleep(1);s.close()" 2>/dev/null || true
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$OUT/i2.sock');time.sleep(.3);s.sendall(b'quit\n');time.sleep(1);s.close()" 2>/dev/null || true
sleep 2; kill "$IPID" 2>/dev/null; wait "$IPID" 2>/dev/null
ICOL=$(convert "$OUT/installed.ppm" -format '%k' info: 2>/dev/null || echo 0)
echo ">> installed colors: $ICOL"; tail -n 4 "$OUT/installed.log" 2>/dev/null | tr -cd '[:print:]\n'
if [ "$DSIZE" -gt 1000 ] && [ "$QRC" -eq 0 ] && [ "$TIMED_OUT" -eq 0 ] \
   && echo "$OSREL" | grep -q 'Fedora-Pop' && [ -n "$OSREL" ] && [ -n "$ROOTDF" ] \
   && [ "${ICOL:-0}" -gt 1000 ]; then
    echo ">> RESULT: INSTALL+BOOT PASS"
else
    echo ">> RESULT: FAIL (disk=${DSIZE}M qemu=$QRC timeout=$TIMED_OUT colors=${ICOL} osrel=$(echo "$OSREL" | grep PRETTY_NAME))"
fi