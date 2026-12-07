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
        keys = {
            "fedora": (
                "file:///usr/share/pki/rpm-gpg/"
                "RPM-GPG-KEY-fedora-45-primary"
            ),
            "updates": (
                "file:///usr/share/pki/rpm-gpg/"
                "RPM-GPG-KEY-fedora-45-primary"
            ),
            "rpmfusion-free": (
                "file:///usr/share/distribution-gpg-keys/rpmfusion/"
                "RPM-GPG-KEY-rpmfusion-free-fedora-2020"
            ),
            "rpmfusion-nonfree": (
                "file:///usr/share/distribution-gpg-keys/rpmfusion/"
                "RPM-GPG-KEY-rpmfusion-nonfree-fedora-2020"
            ),
        }
        if repo.id not in keys:
            raise CreatorError(
                "No trusted signing key configured for repository "
                + str(repo.id)
            )
        repo.gpgcheck = True
        repo.gpgkey = (keys[repo.id],)
        repo.enable()"""

if s.count(anchor) != 1:
    raise SystemExit("ERROR: Repository anchor mismatch")

s = s.replace(anchor, replacement, 1)

anchor = "        # FIXME: sigcheck?"

replacement = """        import subprocess
        from pathlib import Path

        keys = (
            "/usr/share/pki/rpm-gpg/RPM-GPG-KEY-fedora-45-primary",
            "/usr/share/distribution-gpg-keys/rpmfusion/"
            "RPM-GPG-KEY-rpmfusion-free-fedora-2020",
            "/usr/share/distribution-gpg-keys/rpmfusion/"
            "RPM-GPG-KEY-rpmfusion-nonfree-fedora-2020",
        )

        for key in keys:
            if not Path(key).is_file():
                raise CreatorError("RPM signing key is missing: " + key)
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
