# DragonPlymouth — Unified Integration Framework Alpha 001

Status: **implementation + static verification complete; runtime boot compatibility NOT yet verified.**
Date: 2026-12-02
Scope: Fedora-Pop-OSRemix, Fedora-Pop-Theme, DragonNova / DragonNova-Builder (COSMIC + Fedora).

> This document deliberately separates **Verified** (reproducible on this host without
> touching the boot chain) from **Proposed / unverified** (needs a real boot test).
> No claim of full Fedora/COSMIC/Pop!_OS/DragonNova compatibility is made from
> theme-configuration checks alone.

---

## 1. Constraints honoured

- Physical host boot configuration was **not** modified (no `plymouth-set-default-theme`
  run on the host, no edits under host `/etc`, `/usr/share/plymouth`).
- Existing ISO builds under `Fedora-Pop-OSRemix/build/*.iso` were **not** touched.
- Existing regression tests under `Fedora-Pop-OSRemix/tests/` were **not** modified.
- Original Fedora (`spinner`) and Pop!_OS (`charge`) themes are **preserved**; the new
  theme is additive and RPM-conflict-free.

---

## 2. Documentation index (Markdown across projects)

| Document | Project | Purpose |
|---|---|---|
| `README.md` | Fedora-Pop-OSRemix | Remix overview, build & install flow, "how the OS is defined". |
| `kickstart/fedora-pop.ks` | Fedora-Pop-OSRemix | Base packages, `%post` overlay apply, **plymouth default selection**, dracut, services. |
| `docs/DragonPlymouth-Alpha001.md` | Fedora-Pop-OSRemix | This document. |
| `scripts/build-in-fedora.sh` / `build-on-host.sh` | Fedora-Pop-OSRemix | Container build entry points (all ISO versions). |
| `install.sh` | Fedora-Pop-Theme | Standalone user-theme installer (GTK/icons/cursors/COSMIC/sounds/**plymouth**/fonts). |
| `validate-theme.sh` | Fedora-Pop-Theme | Post-install validator (read-only). |
| `fedora-pop-theme-manager` | Fedora-Pop-Theme | CLI: install/uninstall/light/dark/**plymouth**/status. |
| `wallpapers/README.md` | Fedora-Pop-Theme | Wallpaper sourcing & naming. |
| `plymouth/fedora-pop/fedora-pop.plymouth` | Fedora-Pop-Theme | **New unified descriptor** (two-step, black bg, RPM-conflict-free). |
| `plymouth/charge/charge.plymouth` | Fedora-Pop-Theme | Legacy charge descriptor (ImageDir fixed). |
| `plymouth/spinner/spinner.plymouth` | Fedora-Pop-Theme | Legacy spinner descriptor (double-slash fixed). |
| `README.md`, `AGENTS.md` | cosmic-term-src | COSMIC terminal (alacritty + cosmic-text); trail context graph. |
| `README.md`, `AGENTS.md`, `CHANGELOG.md` | cosmic-text-compat | cosmic-text 0.19.0 + PR#507 monospace-cell backport; trail graph. |
| `cosmic-term-debug-notes.md` | ~/ | Debug terminal build notes (PR#507 backport test). |
| `COSMIC-FOOTER-REPORT.md` | opencode-dist | COSMIC Terminal footer-jitter root cause + patches (rendering, not boot). |
| `README.md`, `AGENTS.md`, `HANDOFF.md`, `docs/*`, `reports/*`, `analysis/*` | nvdriver | Clean-room NVIDIA driver; machine-safety rules (no reboots/GPU resets). |
| `images/*.qcow2`, `*.sha256` | DragonNova | Alpha002/003 disk images (no Markdown). |
| `cache/ logs/ output/ tmp/` | DragonNova-Builder | Build scratch (no Markdown). |
| `session-ses_dd91.md`, `session-ses_dd93.md` | ~/ | Prior session transcripts (theme + remix build history). |

Unresolved doc gaps: DragonNova and DragonNova-Builder contain **no** Markdown; there is
no top-level `Fedora-Pop-Theme/README.md`; no COSMIC-upstream docs are vendored locally.

---

## 3. Root cause of the Fedora↔COSMIC/Pop Plymouth conflict

1. **RPM-owned theme dirs.** Fedora's `plymouth-theme-spinner` RPM owns
   `/usr/share/plymouth/themes/spinner`. The remix previously wrote custom assets into
   distribution-managed theme directories → package/upgrade conflicts and shadowing.
2. **Path mismatch.** `charge.plymouth` pointed `ImageDir` at
   `/usr/share/plymouth/themes/Fedora-Pop/charge`, but the overlay installed to
   `/usr/share/plymouth/themes/charge` (no `Fedora-Pop/` level).
3. **Missing descriptor.** The overlay's `charge/` shipped PNGs but **no `charge.plymouth`**.
4. **Spinner double slash.** `ImageDir=/usr/share/plymouth/themes//spinner`.
5. **No default selected.** Nothing in the build selected a theme, so Fedora's default
   `spinner` always won and the custom look never appeared.

---

## 4. Changes made (files)

New / changed:
- **New** `Fedora-Pop-Theme/plymouth/fedora-pop/` — 74 files: `fedora-pop.plymouth` +
  shared assets (watermark, throbber-0001..0030, animation-0001..0036, bullet, capslock,
  entry, keyboard, keymap-render, lock).
- **New (overlay)** `Fedora-Pop-OSRemix/overlay/usr/share/plymouth/themes/fedora-pop/` —
  byte-identical copy of the source theme.
- **Overlay fix** added `.../overlay/usr/share/plymouth/themes/charge/charge.plymouth`.
- `plymouth/charge/charge.plymouth` — `ImageDir` → `/usr/share/plymouth/themes/charge`.
- `plymouth/spinner/spinner.plymouth` — `ImageDir` → `/usr/share/plymouth/themes/spinner`.
- `kickstart/fedora-pop.ks` — `%post` now writes `/etc/plymouth/plymouthd.conf`
  (`Theme=fedora-pop`, `ShowDelay=0`) **before** the dracut step, so the theme is baked
  into the live initramfs and persists to the installed rootfs.
- `install.sh` — installs `fedora-pop` + `charge` + `spinner` into
  `~/.local/share/plymouth/themes/`; default hint updated to `fedora-pop`.
- `validate-theme.sh` — Plymouth checks updated to the new layout.
- `fedora-pop-theme-manager` — `plymouth` command, uninstall, and help text updated.
- `README.md` — "Look" line updated to `fedora-pop` default.

---

## 5. Verified (static, reproducible on this host)

- `bash -n` passes for: `install.sh`, `validate-theme.sh`, `fedora-pop-theme-manager`,
  `build-in-fedora.sh`, `build-on-host.sh`, `fedora-pop-setup`, `fedora-pop-theme`.
- Source and overlay `fedora-pop.plymouth` are **byte-identical** (`diff -q` clean).
- Descriptors resolve: `ModuleName=two-step`, `ImageDir=/usr/share/plymouth/themes/fedora-pop`,
  `BackgroundStartColor=0x000000`; the source `ImageDir` directory exists.
- No leftover `themes//` or `themes/Fedora-Pop/charge` references remain.
- `validate-theme.sh` runs cleanly; the only 2 reported errors are that `fedora-pop` and
  `charge` are **not installed in the host user dir** — expected, because the host was
  intentionally not modified. (`spinner` is present from a prior install.)

Not verified here (requires a real boot): actual Plymouth rendering, handover, and
per-distro behaviour — see §6/§7.

---

## 6. Proposed / unverified — runtime test matrix (NOT yet executed)

Each cell must be validated on real hardware/VM before any compatibility claim:

| Target | Boot splash shows fedora-pop | Clean handover to DM | Headless fallback OK |
|---|---|---|---|
| Fedora 45 GNOME (live ISO) | ☐ | ☐ | ☐ |
| Fedora 45 COSMIC (live ISO) | ☐ | ☐ | ☐ |
| Pop!_OS COSMIC (host) | ☐ | ☐ | ☐ |
| DragonNova Alpha00x | ☐ | ☐ | ☐ |

Investigation items still open (design review + boot test required):
- **Plymouth termination / systemd ordering** — confirm `plymouth-quit` fires after DM
  handover and does not race `graphical.target`.
- **Display-manager handover** — GDM (Fedora) vs cosmic-greeter (Pop/COSMIC) both release
  the DRM master to Plymouth and back.
- **Wayland / DRM-KMS** — two-step uses the DRM backend; verify on KMS and on
  `nomodeset`/headless (serial console) paths.
- **Headless / serial fallback** — Alpha004–008 serial console must still work with the
  splash enabled (do not regress `serial-login.service`).

---

## 7. Retained capabilities (unchanged by the redesign)

- Password / passphrase entry (two-step `entry.png`, `keyboard.png`, `lock.png`,
  `capslock.png`, `keymap-render.png`, `bullet.png`).
- Encrypted-disk unlock prompt (Plymouth `text` flow is untouched).
- Update / system-upgrade / firmware-upgrade / system-reset progress + recovery messages
  (all `[updates]`/`[system-upgrade]`/`[firmware-upgrade]`/`[system-reset]` sections kept).

---

## 8. Shared assets vs distribution-specific configuration

- **Shared (distribution-agnostic) assets:** `watermark.png`, `throbber-*.png`,
  `animation-*.png`, `bullet.png`, `capslock.png`, `entry.png`, `keyboard.png`,
  `keymap-render.png`, `lock.png`. These are pixel assets reusable by any distro.
- **Distribution-specific configuration:** `fedora-pop.plymouth` (absolute `ImageDir`,
  `BackgroundStartColor`, fonts) and `/etc/plymouth/plymouthd.conf` (`Theme=`). The
  descriptor is the only file that needs per-distro adjustment (e.g. a different
  `ImageDir` prefix for a non-`/usr/share` install).

Separation is currently logical (same directory, distinct file roles). A future
`shared-assets/` + per-distro descriptor split is possible because `ImageDir` may point
at any path; not done here to avoid destabilising the build.

---

## 9. Next steps

1. Run the §6 matrix on each target; record results in a new `reports/` file (verified only).
2. If a distro needs a non-standard theme root, add a per-distro descriptor rather than
   editing shared assets.
3. `trail build` the touched repos after the change set is committed (cosmic repos only).
4. Do not run `plymouth-set-default-theme` on the physical host; test in VMs/ISO boots.

---

## 10. Additional cross-distro fixes (Alpha 001b) — "what else was broken"

Found while auditing the overlay for Fedora/COSMIC/Pop!_OS/DragonNova consistency:

1. **Flatpak apps got the wrong theme.** The shipped `overlay/usr/bin/fedora-pop-flatpak`
   forced `GTK_THEME=Adwaita` / `ICON_THEME=Adwaita`, while the whole desktop is
   `Fedora-Pop` (the standalone `Fedora-Pop-Theme/flatpak/override-federapop.sh` already
   used `Fedora-Pop`). → Fixed the shipped script to `Fedora-Pop` so Flatpak apps match
   the desktop on every version.
2. **Cursor theme name mismatch (cursor fell back to default).** The installed cursor theme
   is `Fedora-Pop-cursors` (dir name), but dconf, `fedora-pop-setup`, `fedora-pop-theme`,
   and both `gtk-2.0/gtkrc` + `portal/settings.ini` asked for `Fedora-Pop` (non-existent).
   → Fixed all to `Fedora-Pop-cursors`.

Verified: `bash -n` clean on the changed scripts; no wrong cursor refs remain;
`tests/check-install-fixes.sh` still `RESULT: PASS`.

### Known-but-not-changed (intentional / needs a decision, not a defect)
- **Color scheme:** remix dconf/setup/theme use `prefer-dark` (intended dark look);
  standalone `install.sh` uses `prefer-light` for the Pop host. Left as-is (host choice).
- **Duplicate theme applier:** `fedora-pop-theme` runs both as a
  `graphical-session.target` unit and as an autostart `.desktop`. Harmless (idempotent
  `gsettings`), but redundant — collapse to one path if desired.
- **Dev password in `install.ks`:** a hardcoded throwaway `pop` password exists for the
  isolated test VM and **must be rotated/removed before any production release** (already
  flagged in-file).

---

## 11. Plymouth debugger (Alpha 001c)

Added `scripts/plymouth-doctor.py` — a static Plymouth theme validator that does **not**
run `plymouthd` or touch the host boot chain. It checks: single `<name>.plymouth` matching
its directory, `[Plymouth Theme]` Name/ModuleName, `ImageDir` resolution
(absolute / `--root` remap / theme-dir fallback), two-step frames
(`throbber-*`/`progress-*`), `watermark.png`, and the six password-entry images; plus a
`--conf` cross-check that `plymouthd.conf` `Theme=` resolves to a real theme dir.

Run:
```
python3 scripts/plymouth-doctor.py <theme-dir>... [--root <overlay>] \
    [--conf <plymouthd.conf> --themes-root <themes>]
```

Result on this host (read-only): **PASS (0 errors)** for source + overlay
`fedora-pop`, `charge`, `spinner`, and the generated `plymouthd.conf`
(`Theme=fedora-pop` resolves). The legacy `charge` theme was completed with the missing
`watermark.png` + password images (source + overlay) so every theme is fully functional.
(The host's own `/usr/share/plymouth/themes/pop-basic` fails the frames check — that is
Pop!_OS's theme, not ours, and is not modified.)

---

## 12. Verification summary (all static checks green)

| Check | Result |
|---|---|
| `bash -n` on all shell scripts (install/validate/manager/build/setup/theme/flatpak) | PASS |
| `py_compile` on `scripts/patch-imgcreate.py`, `patch-rpm-trust.py` | PASS |
| Kickstart `%post` body extracted + `bash -n` | PASS (116 lines) |
| `plymouth-doctor.py` on source + overlay `fedora-pop`/`charge`/`spinner` + `plymouthd.conf` | PASS (0 errors) |
| `tests/check-install-fixes.sh` regression guard | PASS |
| `validate-theme.sh` | runs; only "errors" = new themes not installed on host (host untouched) |
| Consistency sweep (cursor name, flatpak theme, plymouth default) | clean |

### Remaining — requires QEMU/KVM VM (NOT run here; heavy, needs root/KVM)
These boot real VMs and create qcow2 disks; run manually when a build exists:
```
./tests/verify-iso.sh build/Fedora-Pop-45.iso        # headless BIOS+UEFI boot + colour-count
./tests/install-test.sh build/Fedora-Pop-45.iso      # direct-kernel install to qcow2, boot disk
./tests/install-test2.sh build/Fedora-Pop-45.iso     # live-desktop Anaconda install
./tests/autoinstall-test.sh build/Fedora-Pop-45.iso  # gated serial autoinstall (fedora-pop.install=1)
```
The §6 matrix (Plymouth actually rendering on Fedora GNOME/COSMIC, Pop COSMIC, DragonNova)
must be filled from those boots before any compatibility claim.