#!/usr/bin/env python3
"""Plymouth doctor — static validator for Plymouth themes (no host boot changes).

Validates a theme directory the way plymouth-set-default-theme / plymouthd would
load it, without running plymouthd or touching the host boot chain.

Checks per theme:
  * exactly one <name>.plymouth descriptor, named after its directory
  * [Plymouth Theme] has Name + ModuleName
  * ImageDir resolves to a real directory (absolute, --root-remapped, or theme dir)
  * two-step required/optional assets (throbber-* or progress-*, watermark,
    password-entry images)
Global:
  * --conf plymouthd.conf  -> its Theme= must resolve to a theme dir under --themes

Exit code 0 = all PASS, 1 = any FAIL.
"""
import argparse
import configparser
import glob
import os
import sys

TWO_STEP_REQUIRED_ONE_OF = ("throbber-*.png", "progress-*.png")
TWO_STEP_PASSWORD = ("entry.png", "keyboard.png", "lock.png", "capslock.png",
                     "keymap-render.png", "bullet.png")


def resolve_image_dir(image_dir, theme_dir, root):
    if image_dir and os.path.isdir(image_dir):
        return image_dir, "absolute"
    if root and image_dir:
        cand = os.path.join(root, image_dir.lstrip("/"))
        if os.path.isdir(cand):
            return cand, "root-remap"
    return theme_dir, "theme-dir-fallback"


def check_theme(theme_dir, root):
    name = os.path.basename(theme_dir.rstrip("/"))
    errs, warns, notes = [], [], []
    descriptors = glob.glob(os.path.join(theme_dir, "*.plymouth"))
    if len(descriptors) != 1:
        return [f"expected exactly one *.plymouth, found {len(descriptors)}"], [], []
    desc = descriptors[0]
    desc_name = os.path.splitext(os.path.basename(desc))[0]
    if desc_name != name:
        errs.append(f"descriptor '{desc_name}.plymouth' != dir name '{name}' "
                    f"(plymouth-set-default-theme {name} would fail)")
    cp = configparser.ConfigParser(strict=False)
    try:
        cp.read(desc)
    except configparser.Error as e:
        return [f"cannot parse {desc}: {e}"], [], []
    if not cp.has_section("Plymouth Theme"):
        errs.append("missing [Plymouth Theme] section")
    else:
        if not cp.get("Plymouth Theme", "Name", fallback=""):
            errs.append("missing Name=")
        if not cp.get("Plymouth Theme", "ModuleName", fallback=""):
            warns.append("missing ModuleName= (plymouthd assumes two-step)")
    module = cp.get("Plymouth Theme", "ModuleName", fallback="two-step")
    image_dir = cp.get("two-step", "ImageDir", fallback="") if cp.has_section("two-step") else ""
    resolved, how = resolve_image_dir(image_dir, theme_dir, root)
    notes.append(f"ImageDir={image_dir or '<unset>'} -> {resolved} ({how})")
    if not os.path.isdir(resolved):
        errs.append(f"image dir does not exist: {resolved}")
        return errs, warns, notes
    if module == "two-step":
        have = [p for p in TWO_STEP_REQUIRED_ONE_OF if glob.glob(os.path.join(resolved, p))]
        if not have:
            errs.append("two-step: no throbber-*.png or progress-*.png frames")
        else:
            notes.append("frames: " + ", ".join(f"{p}={len(glob.glob(os.path.join(resolved, p)))}"
                                                for p in have))
        if not os.path.exists(os.path.join(resolved, "watermark.png")):
            warns.append("two-step: watermark.png missing (no logo shown)")
        for img in TWO_STEP_PASSWORD:
            if not os.path.exists(os.path.join(resolved, img)):
                warns.append(f"two-step: password image missing: {img}")
    return errs, warns, notes


def check_conf(conf_path, themes_root):
    errs, notes = [], []
    cp = configparser.ConfigParser(strict=False)
    cp.read(conf_path)
    theme = cp.get("Daemon", "Theme", fallback="")
    if not theme:
        errs.append(f"{conf_path}: no Theme= in [Daemon]")
        return errs, notes
    tdir = os.path.join(themes_root, theme)
    if os.path.isdir(tdir):
        notes.append(f"plymouthd.conf Theme={theme} -> {tdir} (exists)")
    else:
        errs.append(f"plymouthd.conf Theme={theme} -> {tdir} (MISSING)")
    return errs, notes


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("themes", nargs="+", help="theme directories to validate")
    ap.add_argument("--root", help="prefix to remap absolute ImageDir (e.g. overlay root)")
    ap.add_argument("--conf", help="plymouthd.conf to cross-check")
    ap.add_argument("--themes-root", help="themes root used with --conf")
    args = ap.parse_args()
    total_err = 0
    for t in args.themes:
        e, w, n = check_theme(t, args.root)
        total_err += len(e)
        status = "FAIL" if e else ("WARN" if w else "PASS")
        print(f"[{status}] {t}")
        for x in n:
            print(f"        note: {x}")
        for x in w:
            print(f"        warn: {x}")
        for x in e:
            print(f"        ERROR: {x}")
    if args.conf:
        e, n = check_conf(args.conf, args.themes_root or "")
        total_err += len(e)
        print(f"[{'FAIL' if e else 'PASS'}] {args.conf}")
        for x in n:
            print(f"        note: {x}")
        for x in e:
            print(f"        ERROR: {x}")
    print(f"\nRESULT: {'PASS' if total_err == 0 else 'FAIL'} ({total_err} error(s))")
    return 0 if total_err == 0 else 1


if __name__ == "__main__":
    sys.exit(main())