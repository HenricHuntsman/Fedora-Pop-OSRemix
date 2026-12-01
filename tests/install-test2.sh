#!/usr/bin/env bash
# Install via the live desktop: boot the ISO, auto-login, open a terminal with
# Ctrl+Alt+T, and run Anaconda in automated mode against a kickstart served over
# QEMU user-net. Then boot the installed disk with no ISO attached.
set -u
ISO="$(readlink -f "${1:-build/Fedora-Pop-45.iso}")"
DISK="${DISK:-$HOME/fp-test.qcow2}"
KS="${KS:-/tmp/ks.cfg}"
WAIT="${WAIT:-720}"
OUT="/tmp/install-test2"
rm -rf "$OUT"; mkdir -p "$OUT"
qemu-img create -f qcow2 "$DISK" 64G >/dev/null
( cd /tmp && python3 -m http.server 8000 >/dev/null 2>&1 ) & HTTP=$!
sleep 1

sendstr() { # $1=socket  $2=string
python3 - "$1" "$2" <<'PY'
import socket,sys,time
sock,s=sys.argv[1],sys.argv[2]
m={' ':'spc','-':'minus','.':'dot',':':'colon','/':'slash','_':'underscore','=':'equal',',':'comma',';':'semicolon'}
sk=socket.socket(socket.AF_UNIX);sk.settimeout(5);sk.connect(sock);time.sleep(.2)
for ch in s:
    k=m.get(ch,ch)
    sk.sendall(("sendkey %s\n"%k).encode());time.sleep(0.03)
sk.close()
PY
}
skey() { python3 - "$1" "$2" <<'PY'
import socket,sys,time
sock,keys=sys.argv[1],sys.argv[2].split()
s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect(sock);time.sleep(.2)
for k in keys: s.sendall(("sendkey %s\n"%k).encode());time.sleep(0.05)
s.close()
PY
}

echo ">> Booting live ISO for automated Anaconda install"
qemu-system-x86_64 -machine q35,accel=kvm -cpu max -m 6144 -smp 4 \
    -cdrom "$ISO" -boot order=d -device virtio-vga -display none \
    -drive file="$DISK",format=qcow2,if=virtio \
    -netdev user,id=n0 -device virtio-net-pci,netdev=n0 \
    -serial file:"$OUT/live.log" -monitor unix:"$OUT/mon.sock",server,nowait & QPID=$!
sleep 70
S="$OUT/mon.sock"
skey "$S" "ctrl alt t"; sleep 3
sendstr "$S" "sudo anaconda --autostep --kickstart http://10.0.2.2:8000/ks.cfg"; sleep 1
skey "$S" "ret"

for _ in $(seq 1 "$WAIT"); do
    sleep 1
    grep -qiE 'Installation complete|Rebooting|Failed|error:' "$OUT/live.log" 2>/dev/null && break
done
sleep 5
kill "$QPID" 2>/dev/null; wait "$QPID" 2>/dev/null; kill "$HTTP" 2>/dev/null
DSIZE=$(du -m "$DISK" | cut -f1)
echo ">> Disk size: ${DSIZE}M"; tail -n 6 "$OUT/live.log" 2>/dev/null

echo ">> Booting installed system (no ISO)..."
qemu-system-x86_64 -machine q35,accel=kvm -cpu max -m 4096 -smp 4 \
    -drive file="$DISK",format=qcow2,if=virtio -boot order=c \
    -device virtio-vga -display none -netdev user,id=n0 -device virtio-net-pci,netdev=n0 \
    -serial file:"$OUT/installed.log" -monitor unix:"$OUT/i2.sock",server,nowait & IPID=$!
sleep 75
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$OUT/i2.sock');time.sleep(.3);s.sendall(b'screendump $OUT/installed.ppm\n');time.sleep(1);s.close()" 2>/dev/null || true
python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.settimeout(5);s.connect('$OUT/i2.sock');time.sleep(.3);s.sendall(b'quit\n');time.sleep(1);s.close()" 2>/dev/null || true
sleep 2; kill "$IPID" 2>/dev/null; wait "$IPID" 2>/dev/null
ICOL=$(convert "$OUT/installed.ppm" -format '%k' info: 2>/dev/null || echo 0)
echo ">> Installed colors: $ICOL"; tail -n 5 "$OUT/installed.log" 2>/dev/null
[ "$DSIZE" -gt 1000 ] && [ "${ICOL:-0}" -gt 1000 ] && echo ">> RESULT: INSTALL+BOOT PASS" || echo ">> RESULT: FAIL (disk=${DSIZE}M colors=${ICOL})"