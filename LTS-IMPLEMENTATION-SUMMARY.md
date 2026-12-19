# Fedora-Pop LTS implementation

The LTS variant has a separate build and verification path. It remains a development image because the Kickstart contains a test password hash.

| Stage | Source | What to check |
| --- | --- | --- |
| Configuration | [Kickstart](kickstart/fedora-pop-lts.ks) | Package selections, account setup and boot configuration |
| Build | [Makefile](Makefile) and [host script](scripts/build-on-host.sh) | `make build-lts` produces the expected ISO |
| Integrity | [Checksum guide](docs/LTS-CHECKSUMS.md) | `make sha256-lts` creates the LTS manifest |
| Boot | [Verification script](tests/verify-iso.sh) | Run `make verify-lts`, then inspect the desktop manually |
| Automation | [GitHub Actions](.github/workflows/build-and-test.yml) | Review the LTS job independently from the three desktop builds |

Follow the [build guide](docs/LTS-BUILD-GUIDE.md) for local tests and the [release checklist](docs/LTS-RELEASE-NOTES.md) for outstanding work.

<details>
<summary>Earlier planning notes</summary>

[View the previous draft](https://github.com/HenricHuntsman/Fedora-Pop-OSRemix/blob/15feea18f6e5fded69175413229b38dabcec4b3c/LTS-IMPLEMENTATION-SUMMARY.md). Treat its dates, estimates and example commands as historical context.

</details>
