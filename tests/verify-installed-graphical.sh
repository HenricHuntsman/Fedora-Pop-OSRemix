#!/usr/bin/env bash
# Verify the INSTALLED DragonNova disk reaches a graphical greeter.
# Headless: plymouth is disabled (bgrt needs a real GOP) and virtio-gpu
# provides /dev/dri. Screenshot pixels are NOT used as proof — systemd is.
#
#   tests/verify-installed-graphical.sh [disk.qcow2] [wait]
set -u
DISK="${1:-$HOME/fp-test.qcow2}"
WAIT="${2:-240}"
OUT="$(mktemp -d)"
LOG="$OUT/serial.log"
MON="$OUT/mon.sock"
VMLINUZ=/tmp/vmlinuz0
INITRD=/tmp/initrd0.img

[ -f "$DISK" ] || { echo "missing disk: $DISK"; exit 2; }
[ -f "$VMLINUZ" ] && [ -f "$INITRD" ] || {
  echo "missing /tmp/vmlinuz0 or /tmp/initrd0.img (extract from the ISO)"; exit 2; }

qemu-system-x86_64 -machine q35,accel=kvm -cpu qemu64 -m 4096 -smp 2 \
  -kernel "$VMLINUZ" -initrd "$INITRD" \
  -append "root=/dev/vda3 rootfstype=ext4 ro rd.luks=0 rd.md=0 rd.dm=0 plymouth.enable=0 console=ttyS0" \
  -drive file="$DISK",format=qcow2,if=virtio \
  -device virtio-gpu-pci -display none -net none \
  -serial "file:$LOG" -monitor "unix:$MON,server,nowait" &
QPID=$!
sleep "$WAIT"
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$MON');time.sleep(.3);s.sendall(b'quit\n');time.sleep(1);s.close()" 2>/dev/null || true
sleep 2; kill "$QPID" 2>/dev/null; wait "$QPID" 2>/dev/null

python3 - "$LOG" <<'PY'
import re, sys
log = open(sys.argv[1], errors="ignore").read()
clean = re.sub(r"\x1b\[[0-9;]*m", "", log)
checks = {
    "multi-user.target":   "Reached target multi-user.target" in clean,
    "graphical.target":    "Reached target graphical.target" in clean,
    "cosmic-greeter":      "Started cosmic-greeter.service" in clean,
    "greeter-daemon":      "Started cosmic-greeter-daemon.service" in clean,
    "plymouth-quit":       "Finished plymouth-quit.service" in clean,
}
for k, v in checks.items():
    print(("PASS" if v else "FAIL"), k)
print()
print("RESULT:", "PASS" if all(checks.values()) else "FAIL")
sys.exit(0 if all(checks.values()) else 1)
PY