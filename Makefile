# Fedora-Pop Remix — professional build entry (Pop!_OS-style targets)
#
#   make            build the live ISO (rootful podman + livecd-creator)
#   make qemu_bios  boot the ISO in BIOS mode
#   make qemu_uefi  boot the ISO in UEFI mode (needs OVMF)
#   make sha256     write build/SHA256SUMS
#   make clean      remove built ISOs (keeps the dnf cache)
#   make distclean  remove ISOs and the cache
#
# Zero telemetry, SELinux enforcing, firewalld and Secure Boot are enforced by
# the kickstart; this Makefile only orchestrates build + verification.

ISO      := build/Fedora-Pop-45.iso
QEMU     ?= qemu-system-x86_64
OVMF_CODE ?= /usr/share/OVMF/OVMF_CODE_4M.fd
OVMF_VARS ?= /usr/share/OVMF/OVMF_VARS_4M.fd

.PHONY: all qemu_bios qemu_uefi verify sha256 clean distclean

all:
	bash scripts/build-on-host.sh

qemu_bios: $(ISO)
	$(QEMU) -machine q35,accel=kvm -cpu max -m 6144 -smp 4 \
		-cdrom $(ISO) -boot order=d -device virtio-vga -display gtk -net none

qemu_uefi: $(ISO)
	@if [ ! -f "$(OVMF_CODE)" ]; then \
		echo "OVMF not found ($(OVMF_CODE)); install ovmf or set OVMF_CODE=..."; exit 1; \
	fi
	cp -f "$(OVMF_VARS)" /tmp/OVMF_VARS.fd
	$(QEMU) -machine q35,accel=kvm -cpu max -m 6144 -smp 4 \
		-cdrom $(ISO) -boot order=d -device virtio-vga -display gtk -net none \
		-drive if=pflash,format=raw,readonly=on,file=$(OVMF_CODE) \
		-drive if=pflash,format=raw,file=/tmp/OVMF_VARS.fd

sha256: $(ISO)
	@cd build && sha256sum $$(basename $(ISO)) > SHA256SUMS && cat SHA256SUMS

verify: $(ISO)
	@tests/verify-iso.sh $(ISO)

clean:
	rm -f build/*.iso build/SHA256SUMS

distclean: clean
	rm -rf build/cache