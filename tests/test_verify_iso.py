"""Offline tests for evidence capture. The monitor fixture does not boot Fedora."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

RUN = Path(__file__).resolve().with_name("verify-iso.sh")
FAKE = r'''#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
args = sys.argv
def option(name):
    return args[args.index(name) + 1]
assert option("-nic") == "none"
if os.getenv("FAIL_START"):
    print("startup failure", file=sys.stderr)
    sys.exit(7)
Path(option("-serial")[5:]).write_bytes(b'quote " and slash \\ and control \x01\n')
assert option("-qmp") == "stdio"
def send(data):
    print(json.dumps(data), flush=True)
send({"QMP": {}})
assert json.loads(input())["execute"] == "qmp_capabilities"
send({"event": "RESUME"})
send({"return": {}})
request = json.loads(input())
assert request["execute"] == "screendump"
if os.getenv("FAIL_CAPTURE"):
    send({"error": {"desc": "capture refused"}})
else:
    pixels = b"".join(bytes((n % 256, n // 256, 10)) for n in range(2048))
    if os.getenv("BLANK"):
        pixels = bytes(len(pixels))
    Path(request["arguments"]["filename"]).write_bytes(b"P6\n64 32\n255\n" + pixels)
    send({"return": {}})
assert json.loads(input())["execute"] == "quit"
send({"return": {}})
'''


class EvidenceTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        fake = self.root / "qemu"
        fake.write_text(FAKE)
        fake.chmod(0o700)
        self.iso = self.root / 'Test "image" with spaces.iso'
        self.iso.write_bytes(b"fixture")
        firmware = self.root / "firmware"
        firmware.write_bytes(b"fixture")
        self.env = dict(os.environ, QEMU=str(fake), OVMF_CODE=str(firmware),
                        OVMF_VARS=str(firmware), WAIT="1")

    def invoke(self, expected, **extra):
        output = subprocess.run(["bash", str(RUN), str(self.iso)], cwd=self.root,
                                env={**self.env, **extra}, text=True,
                                capture_output=True, timeout=15)
        self.assertEqual(output.returncode, expected, output.stderr + output.stdout)
        report = json.loads(output.stdout)
        if expected != 2:
            self.assertEqual(json.loads(Path(report["report"]).read_text()), report)
            self.assertEqual(json.loads((self.root / "build/verify-report.json").read_text()), report)
            self.assertEqual([r["mode"] for r in report["results"]], ["uefi", "bios"])
        return report

    def test_independent_runs(self):
        first = self.invoke(0)
        second = self.invoke(1, BLANK="1")
        self.assertNotEqual(first["report"], second["report"])
        self.assertTrue(Path(first["report"]).exists())
        for item in first["results"]:
            self.assertIn("\x01", item["serial_tail"])
            self.assertEqual(item["colors"], 2048)
            self.assertTrue(Path(item["screenshot"]).exists())
        self.assertFalse(second["overall"])

    def test_qemu_exit(self):
        for item in self.invoke(1, FAIL_START="1")["results"]:
            self.assertIn("status 7", item["error"])
            self.assertIn("startup failure", Path(item["qemu_log"]).read_text())

    def test_monitor_error(self):
        for item in self.invoke(1, FAIL_CAPTURE="1")["results"]:
            self.assertIn("capture refused", item["error"])

    def test_missing_firmware_keeps_bios_evidence(self):
        uefi, bios = self.invoke(1, OVMF_CODE="missing")["results"]
        self.assertFalse(uefi["passed"])
        self.assertTrue(bios["passed"])

    def test_invalid_inputs(self):
        self.assertIn("WAIT", self.invoke(2, WAIT="0")["error"])
        self.iso.unlink()
        self.assertIn("ISO", self.invoke(2)["error"])


if __name__ == "__main__":
    unittest.main()
