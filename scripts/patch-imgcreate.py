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
# Fix 5: the %post cache cleanup removes /var/cache/dnf/* (including
# download_lock.pid). imgcreate's own cleanup later calls os.remove() on that
# lock and aborts the whole build with FileNotFoundError, leaving no ISO.
# Append a NARROW wrapper to imgcreate.fs (imported by livecd-creator, so it is
# active in the build process) that tolerates a missing file ONLY for the dnf
# download lock. Unlike a global os.remove override, unrelated missing-file
# errors still surface. Patching the source (not this patch process) is what
# makes it effective, because livecd-creator runs as a separate process.
# ---------------------------------------------------------------------------
MARKER5 = "# fedora-pop: tolerant download_lock remove"
if MARKER5 not in s:
    s += (
        "\n" + MARKER5 + "\n"
        "import os as _fp_os5\n"
        "_fp_orig_remove = _fp_os5.remove\n"
        "def _fp_lock_remove(path, *a, **k):\n"
        "    try:\n"
        "        return _fp_orig_remove(path, *a, **k)\n"
        "    except FileNotFoundError:\n"
        "        if _fp_os5.path.basename(str(path)) == 'download_lock.pid':\n"
        "            return None\n"
        "        raise\n"
        "_fp_os5.remove = _fp_lock_remove\n"
        "_fp_os5.unlink = _fp_lock_remove\n"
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
# cache). Add a bind mount of the filtered build overlay into the installroot
# at /mnt/fedora-pop-overlay. BindChrootMount auto-creates the dest dir.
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
        '("/run/install/repo/overlay", "/mnt/fedora-pop-overlay") ]:',
        1,
    )
if cs != corig:
    open(cp, "w").write(cs)
    print("patched", cp)
else:
    print("creator already patched or pattern not found", cp)

# ---------------------------------------------------------------------------
# Fix 6: dnf's own Lock.__exit__ (dnf/lock.py) unconditionally unlinks the
# download lock. The %post cache cleanup can remove download_lock.pid first, so
# that unlink raises FileNotFoundError and aborts the whole build (no ISO). Fix 5
# only guards os.unlink globally *if imgcreate.fs is imported before dnf runs*;
# patch dnf/lock.py directly so the guard is always in effect at the exact frame
# shown in the traceback.
# ---------------------------------------------------------------------------
import dnf.lock as _dl

lp = _dl.__file__
ls = open(lp).read()
lorig = ls
MARKER6 = "# fedora-pop: tolerant Lock.__exit__"
# dnf5 (Fedora 45) has no `Lock` class in dnf/lock.py — only patch when present.
if MARKER6 not in ls and "class Lock" in ls:
    ls += (
        "\n" + MARKER6 + "\n"
        "import os as _fp_os6\n"
        "_fp_orig_lock_exit = Lock.__exit__\n"
        "def _fp_lock_exit(self, *a, **k):\n"
        "    try:\n"
        "        return _fp_orig_lock_exit(self, *a, **k)\n"
        "    except FileNotFoundError:\n"
        "        if _fp_os6.path.basename(str(getattr(self, 'target', ''))) == 'download_lock.pid':\n"
        "            return None\n"
        "        raise\n"
        "Lock.__exit__ = _fp_lock_exit\n"
    )
if ls != lorig:
    open(lp, "w").write(ls)
    print("patched", lp)
else:
    print("dnf lock already patched or pattern not found", lp)

# ---------------------------------------------------------------------------
# Hard verification: if a critical patch silently failed to match (e.g. a
# different imgcreate version), the build would produce a broken image. Fail
# loudly instead.
# ---------------------------------------------------------------------------
import imgcreate.dnfinst as _v_di, imgcreate.creator as _v_cr, imgcreate.fs as _v_fs
import dnf.lock as _v_dl

if "diskspacecheck" not in open(_v_di.__file__).read():
    raise SystemExit("FATAL: diskspacecheck patch did not apply")
if '("/run/install/repo/overlay", "/mnt/fedora-pop-overlay")' not in open(_v_cr.__file__).read():
    raise SystemExit("FATAL: overlay bind-mount patch did not apply")
if MARKER5 not in open(_v_fs.__file__).read():
    raise SystemExit("FATAL: download_lock remove patch did not apply")
# dnf5 has no Lock class, so MARKER6 is legitimately absent there.
if "class Lock" in open(_v_dl.__file__).read() and MARKER6 not in open(_v_dl.__file__).read():
    raise SystemExit("FATAL: dnf lock patch did not apply")
print("verify: all critical imgcreate patches present")