#!/usr/bin/env bash
# Headless BIOS + UEFI boot verification for the Fedora-Pop live ISO.
# Boots the ISO in QEMU (no display), captures a framebuffer screenshot via the
# QEMU monitor, and judges success by rendered colour count (a blank/UEFI-shell
# screen has very few colours; a booted GNOME desktop has tens of thousands).
# Emits a JSON report to stdout and build/verify-report.json.
set -u

ISO="$(readlink -f "${1:-build/Fedora-Pop-45.iso}")"
WAIT="${WAIT:-90}"
OUT="$(readlink -f build/verify)"
OVMF_CODE="${OVMF_CODE:-/usr/share/OVMF/OVMF_CODE_4M.fd}"
OVMF_VARS="${OVMF_VARS:-/usr/share/OVMF/OVMF_VARS_4M.fd}"
QEMU="${QEMU:-qemu-system-x86_64}"

if [ ! -f "$ISO" ]; then
    echo "{\"error\":\"ISO not found: $ISO\"}"
    exit 2
fi
mkdir -p "$OUT"

if [ -w /dev/kvm ]; then ACCEL="kvm"; else ACCEL="tcg"; fi

monitor_cmd() {
    python3 - "$1" "$2" <<'PY' 2>/dev/null || true
import socket, sys, time
sock, cmd = sys.argv[1], sys.argv[2]
try:
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.settimeout(5)
    s.connect(sock)
    time.sleep(0.3)
    s.sendall((cmd + "\n").encode())
    time.sleep(1.0)
    s.close()
except Exception:
    pass
PY
}

run_boot() {
    mode="$1"
    sock="$OUT/$mode.mon.sock"
    serial="$OUT/$mode.serial.log"
    shot="$OUT/$mode.ppm"
    rm -f "$sock" "$serial" "$shot"
    args=(-machine q35,accel="$ACCEL" -cpu max -m 4096 -smp 2
          -cdrom "$ISO" -boot order=d -vga std -display none
          -net none -no-reboot
          -monitor "unix:$sock,server,nowait" -serial "file:$serial")
    if [ "$mode" = "uefi" ]; then
        # pflash vars must live on tmpfs; QEMU segfaults writing them on ext4.
        # Use a unique mktemp file so concurrent/repeated runs never collide.
        VARS="$(mktemp /tmp/verify-OVMF_VARS.XXXXXX.fd)"
        cp -f "$OVMF_VARS" "$VARS"
        args+=(-drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE"
               -drive if=pflash,format=raw,file="$VARS")
    fi
    "$QEMU" "${args[@]}" >/dev/null 2>&1 &
    bpid=$!
    sleep "$WAIT"
    if kill -0 "$bpid" 2>/dev/null; then
        monitor_cmd "$sock" "screendump $shot"
        monitor_cmd "$sock" "quit"
        for _ in 1 2 3 4 5 6 7 8 9 10; do
            kill -0 "$bpid" 2>/dev/null || break
            sleep 1
        done
        kill "$bpid" 2>/dev/null || true
    fi
    wait "$bpid" 2>/dev/null || true
    colors=0
    if [ -s "$shot" ]; then
        colors="$(convert "$shot" -format '%k' info: 2>/dev/null || echo 0)"
    fi
    COLORS="$colors"; SERIAL="$serial"; SHOT="$shot"
}

report=""
overall=0
for mode in uefi bios; do
    run_boot "$mode"
    if [ "${COLORS:-0}" -gt 1000 ] 2>/dev/null; then passed=true; else passed=false; overall=1; fi
    tail_log="$(tail -n 3 "$SERIAL" 2>/dev/null | tr -cd '[:print:]\n' | tr '\n' '|' | sed 's/"/\\"/g')"
    entry=$(printf '{"mode":"%s","accel":"%s","colors":%s,"passed":%s,"screenshot":"%s","serial_tail":"%s"}' \
        "$mode" "$ACCEL" "${COLORS:-0}" "$passed" "$SHOT" "$tail_log")
    if [ -z "$report" ]; then report="$entry"; else report="$report,$entry"; fi
    printf '%-5s colors=%-7s passed=%s\n' "$mode" "${COLORS:-0}" "$passed" >&2
done

json="{\"iso\":\"$ISO\",\"accel\":\"$ACCEL\",\"wait\":$WAIT,\"results\":[$report],\"overall\":$([ $overall -eq 0 ] && echo true || echo false)}"
echo "$json" | tee build/verify-report.json
# Validate the report is well-formed JSON (serial tails contain control chars).
python3 -c "import json;json.load(open('build/verify-report.json'))" 2>/dev/null \
    && echo "json: valid" >&2 || echo "json: INVALID" >&2
exit "$overall"