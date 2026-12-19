"""Capture isolated BIOS/UEFI display evidence. Colour counts are a heuristic."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def capture(proc, shot):
    # Use the child process's pipes so long workspace paths and concurrent
    # captures cannot collide on a Unix socket name.
    commands = [
        {"execute": "qmp_capabilities"},
        {"execute": "screendump", "arguments": {"filename": str(shot)}},
        {"execute": "quit"},
    ]
    request = "".join(json.dumps(cmd) + "\n" for cmd in commands)
    data, _ = proc.communicate(request.encode(), timeout=15)
    replies = [json.loads(line) for line in data.splitlines() if line.strip()]
    if not replies or "QMP" not in replies[0]:
        raise RuntimeError("Missing QEMU monitor greeting")
    for reply in replies:
        if "error" in reply:
            raise RuntimeError(str(reply["error"]))
    if proc.returncode or sum("return" in reply for reply in replies) < 2:
        raise RuntimeError("Incomplete QEMU display capture")


def boot(mode, iso, out, accel, wait):
    serial = out / (mode + ".serial.log")
    shot = out / (mode + ".ppm")
    log = out / (mode + ".qemu.log")
    result = dict(mode=mode, accel=accel, colors=0, passed=False,
                  screenshot=str(shot), serial_tail="", qemu_log=str(log))
    try:
        with tempfile.TemporaryDirectory(prefix="fp-boot-") as stage:
            args = [os.getenv("QEMU", "qemu-system-x86_64"),
                    "-machine", "q35,accel=" + accel, "-cpu", "host" if accel == "kvm" else "max",
                    "-m", "4096", "-smp", "2", "-cdrom", str(iso), "-boot", "order=d",
                    "-vga", "std", "-display", "none", "-nic", "none", "-no-reboot",
                    "-qmp", "stdio", "-serial", f"file:{serial}"]
            if mode == "uefi":
                code = Path(os.getenv("OVMF_CODE", "/usr/share/OVMF/OVMF_CODE_4M.fd"))
                template = Path(os.getenv("OVMF_VARS", "/usr/share/OVMF/OVMF_VARS_4M.fd"))
                if not code.is_file() or not code.stat().st_size:
                    raise ValueError(f"Missing or empty UEFI firmware: {code}")
                variables = Path(stage) / "vars.fd"
                shutil.copyfile(template, variables)
                args += ["-drive", f"if=pflash,format=raw,readonly=on,file={code}",
                         "-drive", f"if=pflash,format=raw,file={variables}"]
            with log.open("wb") as output:
                proc = subprocess.Popen(args, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=output)
                try:
                    try:
                        rc = proc.wait(timeout=wait)
                    except subprocess.TimeoutExpired:
                        capture(proc, shot)
                    else:
                        raise RuntimeError(f"QEMU exited before capture (status {rc})")
                finally:
                    if proc.poll() is None:
                        proc.terminate()
                        try:
                            proc.wait(timeout=5)
                        except subprocess.TimeoutExpired:
                            proc.kill()
                            proc.wait()
            if not shot.is_file() or not shot.stat().st_size:
                raise RuntimeError("QEMU produced no screenshot")
            converter = shutil.which("magick") or "convert"
            colors = subprocess.check_output([converter, str(shot), "-format", "%k", "info:"],
                                             text=True, timeout=30)
            result["colors"] = int(colors)
            result["passed"] = result["colors"] > 1000
            if not result["passed"]:
                result["error"] = "Display colour threshold not reached"
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
        result["error"] = str(exc)
    if serial.is_file():
        with serial.open("rb") as handle:
            handle.seek(max(0, serial.stat().st_size - 4096))
            result["serial_tail"] = "|".join(handle.read().decode(errors="replace").splitlines()[-3:])
    return result


def main():
    iso = Path(sys.argv[1] if len(sys.argv) > 1 else "build/Fedora-Pop-45-GNOME.iso").resolve()
    try:
        wait = int(os.getenv("WAIT", "90"))
        if wait < 1:
            raise ValueError("WAIT must be positive")
        if not iso.is_file() or not iso.stat().st_size:
            raise ValueError(f"ISO missing or empty: {iso}")
        root = Path("build/verify").resolve()
        root.mkdir(parents=True, exist_ok=True)
        out = Path(tempfile.mkdtemp(prefix=iso.stem[:72] + "-", dir=root))
        accel = "kvm" if os.access("/dev/kvm", os.R_OK | os.W_OK) else "tcg"
        results = [boot(mode, iso, out, accel, wait) for mode in ("uefi", "bios")]
        report = dict(iso=str(iso), accel=accel, wait=wait, results=results,
                      overall=all(item["passed"] for item in results),
                      report=str(out / "report.json"),
                      scope="Display colour heuristic only. Inspect the desktop and installer manually.")
        data = json.dumps(report)
        (out / "report.json").write_text(data + "\n", encoding="utf-8")
        with tempfile.NamedTemporaryFile(mode="w", dir=root.parent, delete=False) as latest:
            latest.write(data + "\n")
        os.replace(latest.name, root.parent / "verify-report.json")
        print(data)
        return 0 if report["overall"] else 1
    except (OSError, ValueError) as exc:
        print(json.dumps({"error": str(exc)}))
        return 2


if __name__ == "__main__":
    sys.exit(main())
