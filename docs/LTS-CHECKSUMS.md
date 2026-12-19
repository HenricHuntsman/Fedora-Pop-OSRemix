# Check a Fedora-Pop LTS test image

The earlier hash entries were placeholders. Generate a checksum from your own completed build and keep the original manifest for comparison.

## On the build host

Run from the repository root after [building the image](LTS-BUILD-GUIDE.md).

```sh
make sha256-lts
(cd build && sha256sum -c SHA256SUMS-LTS)
```

The [Makefile](../Makefile) writes `build/SHA256SUMS-LTS` for `Fedora-Pop-45-LTS.iso`. Keep the manifest with the source commit and build log.

## After copying the image

Place the trusted original manifest and the copied ISO in the same directory. Run this command there.

```sh
sha256sum -c SHA256SUMS-LTS
```

Expect `Fedora-Pop-45-LTS.iso: OK`. If the check fails, stop and compare the filename and file size. Copy the image again from the original build. Regenerating the manifest from a damaged copy would hide the mismatch.

A matching digest checks the copy against the manifest. It does not verify the publisher or establish that the image boots.

<details>
<summary>Earlier planning notes</summary>

[View the previous draft](https://github.com/HenricHuntsman/Fedora-Pop-OSRemix/blob/15feea18f6e5fded69175413229b38dabcec4b3c/docs/LTS-CHECKSUMS.md). Treat its dates, estimates and example commands as historical context.

</details>
