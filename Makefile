# Fedora-Pop Remix — professional build entry (Pop!_OS-style targets)
#
#   make              build all ISOs (GNOME, KDE, Cinnamon)
#   make gnome        build only GNOME variant
#   make kde          build only KDE Plasma variant
#   make cinnamon     build only Cinnamon variant
#   make build-lts    build LTS variant (enterprise edition)
#   make qemu_bios    boot the GNOME ISO in BIOS mode
#   make qemu_uefi    boot the GNOME ISO in UEFI mode (needs OVMF)
#   make sha256       write build/SHA256SUMS for the three desktop images
#   make clean        remove built ISOs (keeps the dnf cache)
#   make distclean    remove ISOs and the cache
#
# Zero telemetry, SELinux enforcing, firewalld and Secure Boot are enforced by
# the kickstart; this Makefile only orchestrates build + verification.

ISO_GNOME    := build/Fedora-Pop-45-GNOME.iso
ISO_KDE      := build/Fedora-Pop-45-KDE.iso
ISO_CINNAMON := build/Fedora-Pop-45-Cinnamon.iso
ISO_LTS      := build/Fedora-Pop-45-LTS.iso
QEMU         ?= qemu-system-x86_64
OVMF_CODE    ?= /usr/share/OVMF/OVMF_CODE_4M.fd
OVMF_VARS    ?= /usr/share/OVMF/OVMF_VARS_4M.fd

.PHONY: all gnome kde cinnamon lts build-lts qemu_bios qemu_uefi verify sha256 clean distclean

all:
	bash scripts/build-on-host.sh gnome
	bash scripts/build-on-host.sh kde
	bash scripts/build-on-host.sh cinnamon

gnome:
	bash scripts/build-on-host.sh gnome

kde:
	bash scripts/build-on-host.sh kde

cinnamon:
	bash scripts/build-on-host.sh cinnamon

lts: build-lts

build-lts:
	bash scripts/build-on-host.sh lts

qemu_bios: $(ISO_GNOME)
	$(QEMU) -machine q35,accel=kvm -cpu max -m 6144 -smp 4 \
		-cdrom $(ISO_GNOME) -boot order=d -device virtio-vga -display gtk -net none

qemu_uefi: $(ISO_GNOME)
	@if [ ! -f "$(OVMF_CODE)" ]; then \
		echo "OVMF not found ($(OVMF_CODE)); install ovmf or set OVMF_CODE=..."; exit 1; \
	fi
	cp -f "$(OVMF_VARS)" /tmp/OVMF_VARS.fd
	$(QEMU) -machine q35,accel=kvm -cpu max -m 6144 -smp 4 \
		-cdrom $(ISO_GNOME) -boot order=d -device virtio-vga -display gtk -net none \
		-drive if=pflash,format=raw,readonly=on,file=$(OVMF_CODE) \
		-drive if=pflash,format=raw,file=/tmp/OVMF_VARS.fd

# Match the images produced by "make all". LTS is a separate test build.
DESKTOP_ISOS := $(ISO_GNOME) $(ISO_KDE) $(ISO_CINNAMON)
.PHONY: verify-lts sha256-lts

sha256: $(DESKTOP_ISOS)
	@cd build && sha256sum $(notdir $(DESKTOP_ISOS)) > SHA256SUMS && cat SHA256SUMS

sha256-lts: $(ISO_LTS)
	@cd build && sha256sum $(notdir $(ISO_LTS)) > SHA256SUMS-LTS && cat SHA256SUMS-LTS

verify: $(DESKTOP_ISOS)
	@set -e; for iso in $^; do tests/verify-iso.sh "$$iso"; done

verify-lts: $(ISO_LTS)
	@tests/verify-iso.sh "$<"

clean:
	rm -f build/*.iso build/SHA256SUMS build/SHA256SUMS-LTS

distclean: clean
	rm -rf build/cache