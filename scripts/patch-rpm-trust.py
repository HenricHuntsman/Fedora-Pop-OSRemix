#!/usr/bin/env python3

from pathlib import Path
import inspect
import imgcreate.dnfinst as module

p = Path(inspect.getfile(module))
s = p.read_text()

marker = "# DRAGONHUB_RPM_TRUST_V1"

if marker in s:
    print("PASS: RPM trust patch already applied")
    raise SystemExit(0)

# Keep signature checking enabled.
s = s.replace("gpgcheck=0", "gpgcheck=1")

anchor = "        repo.enable()"

replacement = """        # DRAGONHUB_RPM_TRUST_V1
        repo.gpgcheck = True
        repo.gpgkey = (
            "file:///usr/share/pki/rpm-gpg/"
            "RPM-GPG-KEY-fedora-45-primary",
        )
        repo.enable()"""

if s.count(anchor) != 1:
    raise SystemExit("ERROR: Repository anchor mismatch")

s = s.replace(anchor, replacement, 1)

anchor = "        # FIXME: sigcheck?"

replacement = """        import subprocess

        key = (
            "/usr/share/pki/rpm-gpg/"
            "RPM-GPG-KEY-fedora-45-primary"
        )

        subprocess.run(
            ["rpmkeys", "--root", self.conf.installroot,
             "--import", key],
            check=True,
        )

        for pkg in dlpkgs:
            result, message = self.package_signature_check(pkg)
            if result != 0:
                raise CreatorError(
                    "RPM signature verification failed: "
                    + str(pkg) + ": " + str(message)
                )

        print("DRAGONHUB: RPM signatures verified")
"""

if s.count(anchor) != 1:
    raise SystemExit("ERROR: Transaction anchor mismatch")

s = s.replace(anchor, replacement, 1)

compile(s, str(p), "exec")
p.write_text(s)

print("PASS: Fedora RPM trust patch applied")
