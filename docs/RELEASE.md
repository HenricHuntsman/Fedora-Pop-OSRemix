# DragonNova / Fedora-Pop Release Documentation

## Version: Alpha 010
## Date: 2026-12-06

## ISO
- File: build/Fedora-Pop-45.iso
- Size: 2.7 GB
- SHA-256: 1af81ddf0fe1f25ae8676a46ef88e97feb7faf810a5f97907b3d856bf64067cd

## Base
- Fedora 45 Workstation (GNOME/Adwaita)
- Pop!_OS look & feel (COSMIC desktop elements)

## Key Components
- Kernel: 7.3.6-300.fc45.x86_64
- Desktop: GNOME Shell + COSMIC
- Terminal: Ptyxis 50.1
- AI: Ollama (local inference), DragonNova-Studio
- Theme: Fedora-Pop (GTK, GNOME Shell, icons, sounds, fonts, Plymouth)
- Plymouth: fedora-pop theme
- Bootloader: GRUB 2.12 (BIOS + UEFI)

## Build Instructions
```bash
cd ~/Fedora-Pop-OSRemix
make clean && make
make verify
make sha256
```

## Verification
- BIOS boot: PASS (2971 colors)
- UEFI boot: PASS (2966 colors)
- Static defect scan: 0 issues
- Installed disk boot: PASS (reaches login prompts)

## Privacy
- Zero telemetry (no crash/usage reporters)
- SELinux enforcing
- Firewalld enabled
