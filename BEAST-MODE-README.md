# Fedora-Pop Remix for gaming and development

“Beast Mode” is a collection of configuration ideas for gaming, local AI and software development. Start with one of the [desktop images](README.md#choose-a-desktop). There is no separate Beast Mode build target.

## Build a baseline

```sh
git clone https://github.com/HenricHuntsman/Fedora-Pop-OSRemix.git
cd Fedora-Pop-OSRemix
make gnome
bash tests/verify-iso.sh build/Fedora-Pop-45-GNOME.iso
```

Read the [build requirements](README.md#build-and-check-the-images) before running the host build. Inspect the live desktop in a VM before testing on hardware.

## Evaluate a configuration

| Workload | What to record |
| --- | --- |
| Gaming | Game version, compatibility layer, driver, resolution and frame times over the same scene |
| Local AI | Model, precision, context length, peak memory and tokens per second |
| Development | Source revision, compiler, parallel jobs and separate cold and warm build times |

Change one setting at a time and repeat the same workload. Keep the original results alongside the new measurements. A VM boot check cannot establish GPU performance.

Review the [feature guide](docs/BEAST-MODE-GUIDE.md) for ideas and inspect the [benchmark script](scripts/benchmark-system.sh) before running it. For boot issues, see [troubleshooting](docs/TROUBLESHOOTING.md).

<details>
<summary>Earlier planning notes</summary>

[View the previous draft](https://github.com/HenricHuntsman/Fedora-Pop-OSRemix/blob/15feea18f6e5fded69175413229b38dabcec4b3c/BEAST-MODE-README.md). Treat its dates, estimates and example commands as historical context.

</details>
