# Fedora-Pop — a complete Fedora + Pop!_OS remix

A full OS remake: **Fedora 45 Workstation base** with the **Pop!_OS look and
feel** (Adwaita/Fedora theming, Pop layout, wallpapers, fonts, first-run setup).
Built entirely from a kickstart + a filesystem overlay, so every file is
reproducible.

## What's inside

```
Fedora-Pop-OSRemix/
├── kickstart/
│   └── fedora-pop.ks          # base, packages, user, overlay application
├── overlay/                   # the "every file" layer copied into the rootfs
│   ├── etc/                   # os-release, hostname, hosts, issue, dconf defaults, skel
│   ├── usr/bin/               # fedora-pop-setup / -theme / -flatpak
│   └── usr/share/             # icons, cursors, wallpapers, sounds, plymouth, themes
├── scripts/
│   ├── build-on-host.sh       # run this (installs podman if needed)
│   └── build-in-fedora.sh     # runs livecd-creator inside a Fedora 45 container
└── build/                     # output ISO lands here
```

## Build the ISO

On this Pop!_OS machine (needs ~15 GB free, 1.7 TB available):

```bash
cd ~/Fedora-Pop-OSRemix
./scripts/build-on-host.sh
# -> build/Fedora-Pop-45-x86_64.iso
```

The first run pulls the Fedora 45 container image and the package set, so it
takes a while. The ISO is written to `build/`.

## Install it

1. Flash the ISO to USB: `sudo dd if=build/Fedora-Pop-45-x86_64.iso of=/dev/sdX bs=4M status=progress`
2. Boot the USB, install to disk.
3. First boot runs `fedora-pop-setup` once (theme, flatpak, fonts), then the
   desktop comes up in the Fedora-Pop look.

## How the "new OS" is defined

- **Base**: Fedora 45 Workstation (`@^workstation-product-environment`).
- **Look**: Adwaita (Fedora default) + Pop button layout, dark scheme, Fedora 45
  day/night wallpapers, Adwaita Sans/Mono, freedesktop sounds, `fedora-pop`
  plymouth (RPM-conflict-free default; `charge`/`spinner` kept as alternates).
- **Apps**: GNOME core + COSMIC (Pop's desktop apps) + Pop utilities.
- **Defaults**: system gsettings via `/etc/dconf/db/fedora-pop`, seeded into
  `/etc/skel` and the `pop` user.
- **First run**: `fedora-pop-setup.service` (oneshot) finalizes per-user state.

## Cosmic Pop + ChatGPT Linux app compatibility

Compatibility pack for running the upstream **ChatGPT desktop app for Linux** on
**Pop!_OS COSMIC** ("Cosmic Pop"): sourced facts, correct `.deb`/apt route,
Wayland/XWayland + COSMIC + NVIDIA caveats (incl. openai/codex#59193), honest
not-formally-supported status.

- `docs/CHATGPT-LINUX-POP-COSMIC-COMPATIBILITY.md`
- `scripts/chatgpt-linux-pop-cosmic-check.sh` — read-only diagnostic
- `scripts/install-chatgpt-linux-pop-cosmic.sh` — dry-run by default; `--install` to install
- `tests/chatgpt-pop-cosmic-check-test.sh`

This Fedora-based remix output is **not** Pop!_OS COSMIC; on it use the Fedora `.rpm`.

## Notes / limits

- Building a Fedora ISO requires the Fedora toolchain (`livecd-creator`,
  `lorax`, `rpm`, `dnf`) which is **not** on Pop!_OS, hence the container build.
- The overlay is applied by the kickstart `%post` from
  `/run/install/repo/overlay`.
- `rootpw --lock` and `user pop/pop` are placeholders — change before shipping.

## Verified builds

| Build | SHA-256 | check | doctor | BIOS | UEFI |
|---|---|---|---|---|---|
| `Fedora-Pop-45.iso` (from scratch) | `e8e0f80c66f3e8b9e5313863a284b4a441dcb977fbf559abad57ff21564ef6d2` | OK | 0 failures | 2971 colours | 2966 colours (3/4 runs) |

Build from scratch with rootful podman (rootless cannot allocate loop devices):

```bash
sudo bash scripts/build-in-fedora.sh   # or: make
```

UEFI boots GRUB → `Start Fedora Pop`; an intermittent BdsDxe firmware race
remains (~1 in 4 runs) but is not a config defect.