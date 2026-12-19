# Build the Fedora-Pop LTS test image

This development image contains a test password hash. Keep it in an isolated VM and out of public releases.

## Quick start

Use a Linux build host with Git, Make, Podman and sudo access. The [host build script](../scripts/build-on-host.sh) runs a privileged build with loop devices. See [host requirements](../README.md#build-and-check-the-images).

```sh
git clone https://github.com/HenricHuntsman/Fedora-Pop-OSRemix.git
cd Fedora-Pop-OSRemix
make build-lts
make sha256-lts
make verify-lts
```

Run each command only after the previous one succeeds. The expected output is `build/Fedora-Pop-45-LTS.iso`. The desktop targets `make all`, `make sha256` and `make verify` cover a different image set.

## Testing and verification

- Check the [local checksum](LTS-CHECKSUMS.md) after copying the ISO.
- Review the [QEMU check](../tests/verify-iso.sh) and inspect boot progress manually. Record whether the live desktop starts and whether the installer opens.
- If a build fails, capture the commit, target and first failing command. Compare with the [CI workflow](../.github/workflows/build-and-test.yml) and [troubleshooting guide](TROUBLESHOOTING.md).

Return to the [LTS overview](LTS-VARIANT.md).

<details>
<summary>Earlier planning notes</summary>

[View the previous draft](https://github.com/HenricHuntsman/Fedora-Pop-OSRemix/blob/15feea18f6e5fded69175413229b38dabcec4b3c/docs/LTS-BUILD-GUIDE.md). Treat its dates, estimates and example commands as historical context.

</details>
