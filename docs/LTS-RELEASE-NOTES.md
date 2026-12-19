# Fedora-Pop LTS release checklist

**Development build.** The earlier version and support dates were draft targets. This page records what needs verification before anyone distributes an image.

## Before release

- [ ] Remove the development password hash and inspect the final image for test credentials and unattended installation files.
- [ ] Build from a recorded source commit using the [LTS build guide](LTS-BUILD-GUIDE.md).
- [ ] Verify the boot files, then test BIOS and UEFI startup in separate disposable VMs. Record the live session, installation and first reboot independently.
- [ ] Test package updates after installation and document known regressions.
- [ ] Confirm who maintains the packages and what support window can be offered.
- [ ] Generate [checksums](LTS-CHECKSUMS.md) from the exact candidate and verify a separate copy before publication.

## Evidence to include

Record the source revision, ISO filename, byte count, SHA-256 digest, test environment and links to build logs. Describe any untested configurations explicitly.

See the [variant overview](LTS-VARIANT.md) and [security policy](../SECURITY.md).

<details>
<summary>Earlier planning notes</summary>

[View the previous draft](https://github.com/HenricHuntsman/Fedora-Pop-OSRemix/blob/15feea18f6e5fded69175413229b38dabcec4b3c/docs/LTS-RELEASE-NOTES.md). Treat its dates, estimates and example commands as historical context.

</details>
