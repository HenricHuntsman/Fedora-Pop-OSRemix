# Fedora-Pop cloud images

The [cloud Kickstart](../kickstart/fedora-pop-cloud.ks) and [build workflow](../.github/workflows/cloud-build.yml) are the starting points for testing cloud images. Validate each provider separately before using an image for a workload.

## Choose a provider

| Provider | Deployment instructions | Build script |
| --- | --- | --- |
| AWS | [EC2](CLOUD_DEPLOYMENT.md#aws-deployment) | [Build an AMI](../scripts/build-aws-ami.sh) |
| Google Cloud | [Compute Engine](CLOUD_DEPLOYMENT.md#gcp-deployment) | [Build a GCP image](../scripts/build-gcp-image.sh) |
| Microsoft Azure | [Virtual Machines](CLOUD_DEPLOYMENT.md#azure-deployment) | [Build an Azure image](../scripts/build-azure-image.sh) |

## Test in an isolated account

1. Compare the [quick start](CLOUD_QUICK_START.md) with the selected script. Confirm the account, region, permissions and expected charges before provisioning anything.
2. Boot a disposable instance with restricted network access. Check the serial console, network configuration and SSH key access.
3. Run `cloud-init status --long` and inspect `/var/log/cloud-init-output.log` if setup fails. Redact credentials and instance metadata before sharing logs.
4. Record the image ID, source commit and boot result. Remove test instances, disks and snapshots when finished.

See [deployment and troubleshooting](CLOUD_DEPLOYMENT.md) for more examples and the [project licence](../README.md#license) for attribution.

<details>
<summary>Earlier planning notes</summary>

[View the previous draft](https://github.com/HenricHuntsman/Fedora-Pop-OSRemix/blob/15feea18f6e5fded69175413229b38dabcec4b3c/docs/CLOUD_README.md). Treat its dates, estimates and example commands as historical context.

</details>
