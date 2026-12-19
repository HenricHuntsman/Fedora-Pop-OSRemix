# Fedora-Pop Remix

Build Fedora 45 live images with Pop!_OS-inspired desktop layouts, themes and first-run settings. Each desktop has its own Kickstart file and shares a filesystem overlay.

## Choose a desktop

| Desktop | Build command | Package selection |
| --- | --- | --- |
| [GNOME](docs/GNOME-VARIANT.md) | `make gnome` | [GNOME Kickstart](kickstart/fedora-pop.ks) |
| [KDE Plasma](docs/KDE-VARIANT.md) | `make kde` | [KDE Kickstart](kickstart/fedora-pop-kde.ks) |
| [Cinnamon](docs/CINNAMON-VARIANT.md) | `make cinnamon` | [Cinnamon Kickstart](kickstart/fedora-pop-cinnamon.ks) |

## Build and check the images

Run Make from the root of the checkout. The [host script](scripts/build-on-host.sh) uses sudo and rootful Podman for loop devices. Install Podman first on Fedora. The script’s automatic package installation uses APT.

Choose one desktop above, or run the following sequence for all three. The first build downloads the Fedora container and package set.

```sh
make all
make sha256
make verify
```

The images and `SHA256SUMS` go in `build/`. Check a copied set with `sha256sum -c SHA256SUMS` from that directory. For a single image, run the [QEMU check](tests/verify-iso.sh) directly, for example `bash tests/verify-iso.sh build/Fedora-Pop-45-GNOME.iso`.

The QEMU check requires Python 3, QEMU x86-64, ImageMagick and OVMF. Set `OVMF_CODE` and `OVMF_VARS` if your firmware paths differ from the defaults under `/usr/share/OVMF`. Set `WAIT` to the number of seconds before each capture. The default is 90 seconds per firmware mode.

Each invocation saves a new folder under `build/verify/` with a JSON report, BIOS and UEFI screenshots when available, serial logs and QEMU diagnostics. The latest completed report is also available at `build/verify-report.json`. Look at the screenshots and test the installer manually. Colour counts alone cannot distinguish a live desktop from a splash or error screen.

Run `python3 tests/test_verify_iso.py` to test the evidence collector with simulated QEMU responses. The [firmware check](.github/workflows/boot-verifier.yml) uses an empty disc to exercise capture on real QEMU. Only a separate run with the built ISO can test Fedora startup.

The [LTS configuration](docs/LTS-VARIANT.md) is a separate development build with a test password hash. Keep it out of public releases. Its targets are `make build-lts`, `make sha256-lts` and `make verify-lts`.

## Try a live image

Test the image in a disposable VM first. For a physical machine, write the selected ISO to a spare USB drive with a disk image writer. Confirm the destination carefully because writing the image erases the drive. Boot the live session and check the display, input and storage before opening Anaconda.

## How the "new OS" is defined

- **Base**: Fedora 45 Workstation (`@^workstation-product-environment` or variant-specific group).
- **Look**: Fedora/GNOME/KDE/Cinnamon defaults + Pop!_OS theming, day/night wallpapers, standardized fonts, `fedora-pop` plymouth.
- **Apps**: Desktop core + COSMIC (Pop's desktop apps) + comprehensive development/gaming/multimedia stack.
- **Defaults**: System dconf/kconfig via overlay, seeded into `/etc/skel` and the `pop` user.
- **First run**: `fedora-pop-setup.service` (oneshot) finalizes per-user state.

## Cosmic Pop + ChatGPT Linux app compatibility

Compatibility pack for running the upstream **ChatGPT desktop app for Linux** on **Pop!_OS COSMIC**. See documentation for details:

- `docs/CHATGPT-LINUX-POP-COSMIC-COMPATIBILITY.md`
- `scripts/chatgpt-linux-pop-cosmic-check.sh` — read-only diagnostic
- `scripts/install-chatgpt-linux-pop-cosmic.sh` — dry-run by default; `--install` to install

This Fedora-based remix is **not** Pop!_OS COSMIC; on it use the Fedora `.rpm` or our scripts.

## Notes / limits

- Building a Fedora ISO requires the Fedora toolchain (`livecd-creator`, `lorax`, `rpm`, `dnf`) which is **not** on Pop!_OS, hence the container build.
- The overlay is applied by the kickstart `%post` from `/run/install/repo/overlay`.
- Desktop live sessions use a passwordless auto-login; normal Anaconda installs ask the user to create an account.
- The fixed-password automated installer is test-only and excluded from normal builds. Include it only for local testing with `FEDORA_POP_INCLUDE_TEST_AUTOINSTALL=1 make gnome`; never distribute that ISO.
- The LTS kickstart still has a dev-only password hash and is excluded from tagged releases.

## License

Original project code and documentation are licensed under GPL-3.0-only; see
[LICENSE](LICENSE). Fedora, Pop!_OS, and third-party packages or assets retain
their respective trademarks and licenses.
