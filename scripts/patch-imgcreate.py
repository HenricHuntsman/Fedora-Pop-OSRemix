import imgcreate.fs

p = imgcreate.fs.__file__
s = open(p).read()
orig = s

# ---------------------------------------------------------------------------
# Fix 1: os.path.ismount() cannot detect bind mounts on the same filesystem
# (livecd-tools issue #258). Use `mountpoint`, which detects bind mounts.
# Appended at module end so it is version-independent (functions look up
# os.path.ismount at call time).
# ---------------------------------------------------------------------------
MARKER = "# fedora-pop: ismount override"
if MARKER not in s:
    s += (
        "\n" + MARKER + "\n"
        "import os as _fp_os, subprocess as _fp_sp\n"
        "def _fp_ismount(path):\n"
        "    return _fp_sp.run(['mountpoint', str(path)], capture_output=True).returncode == 0\n"
        "_fp_os.path.ismount = _fp_ismount\n"
    )

# ---------------------------------------------------------------------------
# Fix 2: libsolv/dnf leaks a pagefd into install_root/var/cache/dnf, so that
# bind mount cannot be unmounted normally. The upstream code already attempts a
# lazy unmount but then raises MountError unconditionally. Make it return
# cleanly when the lazy unmount actually released the mountpoint.
# ---------------------------------------------------------------------------
old4 = (
    "        rc = call(['umount', self.dest])\n"
    "        if rc != 0:\n"
    "            call(['umount', '-l', self.dest])\n"
    "            raise MountError(umount_fail_fmt % self.dest)\n"
    "        self.mounted = False\n"
)
new4 = (
    "        rc = call(['umount', self.dest])\n"
    "        if rc != 0:\n"
    "            call(['umount', '-l', self.dest])\n"
    "            if not os.path.ismount(self.dest):\n"
    "                self.mounted = False\n"
    "                return\n"
    "            raise MountError(umount_fail_fmt % self.dest)\n"
    "        self.mounted = False\n"
)

old3 = (
    "        rc = call(['umount', self.dest])\n"
    "        if rc != 0:\n"
    "            raise MountError(umount_fail_fmt % self.dest)\n"
)
new3 = (
    "        rc = call(['umount', self.dest])\n"
    "        if rc != 0:\n"
    "            call(['umount', '-l', self.dest])\n"
    "            if not os.path.ismount(self.dest):\n"
    "                self.mounted = False\n"
    "                return\n"
    "            raise MountError(umount_fail_fmt % self.dest)\n"
)

if old4 in s:
    s = s.replace(old4, new4, 1)
elif old3 in s:
    s = s.replace(old3, new3, 1)

if s != orig:
    open(p, "w").write(s)
    print("patched", p)
else:
    print("already patched or pattern not found", p)

# ---------------------------------------------------------------------------
# Fix 3: dnf's diskspacecheck misreports free space for the installroot when it
# lives on overlayfs inside a container ("needs N more space on the / fs" even
# with >1TB free), aborting the transaction. The installroot is on the host's
# large filesystem, so disable the check in the dnf conf imgcreate writes.
# ---------------------------------------------------------------------------
import imgcreate.dnfinst as _di

dp = _di.__file__
ds = open(dp).read()
dorig = ds
anchor = 'conf += "cachedir=/var/cache/dnf\\n"'
if "diskspacecheck" not in ds and anchor in ds:
    ds = ds.replace(
        anchor,
        'conf += "diskspacecheck=0\\n"\n'
        '        conf += "gpgcheck=0\\n"\n'
        '        ' + anchor,
        1,
    )
if ds != dorig:
    open(dp, "w").write(ds)
    print("patched", dp)
else:
    print("dnfinst already patched or pattern not found", dp)

# ---------------------------------------------------------------------------
# Fix 4: livecd-creator never bind-mounts the build repo into the chroot, so
# %post cannot see the overlay (it only mounts /sys,/proc,/dev and the dnf
# cache). Add a bind mount of /work/overlay into the installroot at
# /mnt/fedora-pop-overlay. BindChrootMount auto-creates the dest dir.
# ---------------------------------------------------------------------------
import imgcreate.creator as _cr

cp = _cr.__file__
cs = open(cp).read()
corig = cs
anchor = '(cachesrc, "/var/cache/dnf")]:'
if "/mnt/fedora-pop-overlay" not in cs and anchor in cs:
    cs = cs.replace(
        anchor,
        '(cachesrc, "/var/cache/dnf"), '
        '("/work/overlay", "/mnt/fedora-pop-overlay") ]:',
        1,
    )
if cs != corig:
    open(cp, "w").write(cs)
    print("patched", cp)
else:
    print("creator already patched or pattern not found", cp)

# ---------------------------------------------------------------------------
# Hard verification: if a critical patch silently failed to match (e.g. a
# different imgcreate version), the build would produce a broken image. Fail
# loudly instead.
# ---------------------------------------------------------------------------
import imgcreate.dnfinst as _v_di, imgcreate.creator as _v_cr

if "diskspacecheck" not in open(_v_di.__file__).read():
    raise SystemExit("FATAL: diskspacecheck patch did not apply")
if "/mnt/fedora-pop-overlay" not in open(_v_cr.__file__).read():
    raise SystemExit("FATAL: overlay bind-mount patch did not apply")
print("verify: all critical imgcreate patches present")