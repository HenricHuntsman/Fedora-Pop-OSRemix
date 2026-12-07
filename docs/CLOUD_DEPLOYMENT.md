# Cloud Deployment Guide — Fedora-Pop Cloud Remix 45

## Overview

Fedora-Pop Cloud is a minimal, enterprise-grade Linux image optimized for multi-cloud deployment (AWS, GCP, Azure). It includes:

- **Containerization**: Docker, Podman, Kubernetes, containerd
- **Cloud Tools**: aws-cli, gcloud, azure-cli, terraform, pulumi
- **Development**: Python 3.11, Node.js, Rust, Go, C/C++, Java
- **AI/ML**: PyTorch, TensorFlow, JAX, CUDA support
- **Monitoring**: Prometheus, Grafana, cloud provider integrations
- **Security**: SELinux enforcing, cloud-init configured, hardened

## Quick Start

### AWS
```bash
./scripts/build-aws-ami.sh --region=us-east-1
# Then: Use AWS Console to register AMI from snapshot
# Launch: aws ec2 run-instances --image-id ami-xxxxx
```

### GCP
```bash
./scripts/build-gcp-image.sh --project=PROJECT_ID
# Launch: gcloud compute instances create my-vm --image-family=fedora-pop-cloud
```

### Azure
```bash
./scripts/build-azure-image.sh --subscription-id=SUBSCRIPTION_ID
# Launch: az vm create --resource-group RG --image IMAGE_ID
```

---

## AWS Deployment

### Architecture
- **Image Format**: VHD (compatible with AWS Marketplace)
- **Hypervisor**: QEMU/KVM with qemu-guest-agent
- **Network**: EC2-metadata v2 (IMDSv2) enforced
- **Storage**: EBS-optimized, GP3 recommended
- **IAM**: Instance Profile support pre-configured

### Cost Estimation

| Instance Type | vCPU | RAM | Price/hr | Price/month |
|---|---|---|---|---|
| t3.micro | 1 | 1 GB | $0.0104 | $7.59 |
| t3.small | 2 | 2 GB | $0.0208 | $15.17 |
| t3.medium | 2 | 4 GB | $0.0416 | $30.34 |
| m6i.large | 2 | 8 GB | $0.096 | $70.08 |
| c6i.large | 2 | 8 GB | $0.085 | $62.05 |
| r6i.large | 2 | 16 GB | $0.126 | $92.02 |
| g4dn.xlarge | 4 | 16 GB (1 GPU) | $0.526 | $384 |

**Storage**: EBS GP3 (3000 IOPS): $0.10/GB/month + $0.015/IOPS/month

### Launch Template Example

```bash
aws ec2 run-instances \
  --image-id ami-xxxxx \
  --instance-type t3.medium \
  --key-name my-key \
  --security-groups default \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=fedora-pop-01}]' \
  --monitoring Enabled=true \
  --metadata-options HttpTokens=required,HttpPutResponseHopLimit=1
```

### Cost Optimization
- **On-Demand**: Standard pricing (shown above)
- **Spot Instances**: 70-90% discount, hourly termination risk
- **Reserved Instances**: 1-year (21% off) or 3-year (40% off)
- **Savings Plans**: 20% off for 1-year, 30% off for 3-year
- **Auto Scaling Groups**: Scale down during off-hours

### Security Best Practices
```bash
# 1. Use Systems Manager Session Manager instead of SSH
aws ssm start-session --target i-xxxxx

# 2. Enable VPC Flow Logs
aws ec2 create-flow-logs \
  --resource-type VPC \
  --resource-ids vpc-xxxxx \
  --traffic-type ALL \
  --log-destination-type cloud-watch-logs

# 3. Enable CloudTrail
aws cloudtrail create-trail \
  --name fedora-pop-trail \
  --s3-bucket-name my-bucket

# 4. Use Security Groups to restrict SSH
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxx \
  --protocol tcp \
  --port 22 \
  --cidr 203.0.113.0/24  # Your IP only

# 5. Use Secrets Manager for credentials
aws secretsmanager create-secret \
  --name fedora-pop/db-password \
  --secret-string '{"username":"admin","password":"..."}' 
```

---

## GCP Deployment

### Architecture
- **Image Format**: tar.gz (streamed to Storage, auto-converted to GCP format)
- **Hypervisor**: KVM with google-compute-engine package
- **Network**: VPC with firewall rules
- **Storage**: Persistent Disks (Standard, Balanced, SSD)
- **Compute**: N-series (general), C-series (compute), M-series (memory)

### Cost Estimation

| Machine Type | vCPU | RAM | Price/hr | Price/month |
|---|---|---|---|---|
| e2-medium | 1 | 4 GB | $0.0334 | $24.41 |
| n2-standard-2 | 2 | 8 GB | $0.0996 | $72.76 |
| n2-standard-4 | 4 | 16 GB | $0.1992 | $145.52 |
| c2-standard-4 | 4 | 16 GB | $0.1900 | $138.80 |
| m2-ultramem-416 | 416 | 5.8 TB | $20.9472 | $15,291 |

**Committed Use Discounts**: 1-year (25% off), 3-year (60% off)
**Storage**: Persistent Disk (Standard): $0.04/GB/month, (SSD): $0.17/GB/month

### Launch Instance

```bash
# From image family
gcloud compute instances create fedora-pop-01 \
  --image-family=fedora-pop-cloud \
  --image-project=PROJECT_ID \
  --machine-type=n2-standard-2 \
  --zone=us-central1-a \
  --boot-disk-size=10GB \
  --boot-disk-type=pd-ssd \
  --enable-display-device \
  --metadata-from-file startup-script=startup.sh

# Connect
gcloud compute ssh fedora-pop-01 --zone=us-central1-a
```

### Cost Optimization
- **Committed Use Discounts**: 25% (1-year) or 60% (3-year)
- **Preemptible VMs**: 70% discount but 24-hour max lifetime
- **Spot VMs**: Even cheaper than Preemptible
- **Automatic discounts**: For consistent usage (10-25%)
- **Budget alerts**: Set `gcloud billing budgets create`
- **Right-sizing**: GCP recommends instances based on usage

### Security Best Practices
```bash
# 1. Enable OS Login for all users
gcloud compute instances create fedora-pop-01 \
  --enable-oslogin

# 2. Use service accounts with minimal permissions
gcloud iam service-accounts create fedora-pop-svc \
  --display-name="Fedora Pop VM Service Account"

gcloud projects add-iam-policy-binding PROJECT_ID \
  --member=serviceAccount:fedora-pop-svc@PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/compute.osLogin

# 3. Configure firewall rules
gcloud compute firewall-rules create allow-ssh \
  --allow=tcp:22 \
  --source-ranges=203.0.113.0/24

# 4. Enable Audit Logging
gcloud logging sinks create cloud-audit-logs \
  logging.googleapis.com/projects/PROJECT_ID/logs/cloudaudit.googleapis.com \
  --log-filter='resource.type="gce_instance"'

# 5. Use Binary Authorization (for container deployments)
gcloud container binauthz policy import policy.yaml
```

---

## Azure Deployment

### Architecture
- **Image Format**: VHD (managed disk format)
- **Hypervisor**: Hyper-V with Hyper-V utilities
- **Network**: Azure Virtual Network with NSGs
- **Storage**: Managed Disks (Standard HDD, SSD, Premium SSD)
- **Compute**: B-series (burstable), D-series (general), E-series (memory)

### Cost Estimation (Pay-As-You-Go)

| VM Size | vCPU | RAM | Price/hr | Price/month |
|---|---|---|---|---|
| Standard_B1s | 1 | 1 GB | $0.012 | $8.76 |
| Standard_B2s | 2 | 4 GB | $0.048 | $35.04 |
| Standard_D2s_v3 | 2 | 8 GB | $0.096 | $70.08 |
| Standard_D4s_v3 | 4 | 16 GB | $0.192 | $140.16 |
| Standard_E2s_v3 | 2 | 16 GB | $0.111 | $81.03 |
| Standard_L8s_v2 | 8 | 64 GB | $0.272 | $198.56 |

**Reserved Instances**: 1-year (21% off), 3-year (35% off)
**Spot VMs**: 90% discount (interruptible)
**Storage**: Managed Disk (Premium SSD): $1.23/month per 100GB

### Launch VM with ARM Template

```bash
az deployment group create \
  --resource-group fedora-pop-cloud \
  --template-file azure-vm-template.json \
  --parameters \
    vmName=fedora-pop-01 \
    vmSize=Standard_B2s \
    adminUsername=azureuser \
    sshKey="$(cat ~/.ssh/id_rsa.pub)" \
    imageId=/subscriptions/SUBSCRIPTION_ID/resourceGroups/GROUP/providers/Microsoft.Compute/images/IMAGE_NAME
```

### Cost Optimization
- **Reserved Instances**: 21% (1-year) or 35% (3-year)
- **Spot VMs**: 90% discount (interruptible)
- **Hybrid Benefit**: BYOL for Windows/SQL Server
- **Budget Management**: Set spending limits
- **Auto-shutdown**: Schedule VM shutdown
- **Azure Hybrid Benefit for Linux**: Bring RHEL/SLES licenses

### Security Best Practices
```bash
# 1. Enable Azure Disk Encryption
az vm encryption enable \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01 \
  --disk-encryption-keyvault /subscriptions/SUBSCRIPTION_ID/resourceGroups/GROUP/providers/Microsoft.KeyVault/vaults/VAULT_NAME

# 2. Use managed identities
az identity create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-identity

az vm identity assign \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01 \
  --identities /subscriptions/SUBSCRIPTION_ID/resourceGroups/fedora-pop-cloud/providers/Microsoft.ManagedIdentity/userAssignedIdentities/fedora-pop-identity

# 3. Configure Network Security Group
az network nsg rule create \
  --resource-group fedora-pop-cloud \
  --nsg-name fedora-pop-nsg \
  --name AllowSSH \
  --priority 1000 \
  --source-address-prefixes 203.0.113.0/24 \
  --protocol Tcp \
  --destination-port-ranges 22 \
  --access Allow

# 4. Enable Azure DDoS Protection
az network public-ip create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-pip \
  --sku Standard \
  --protection-mode DDoS

# 5. Enable Azure Policy for compliance
az policy assignment create \
  --name require-managed-disks \
  --policy require-managed-disks-definition
```

---

## Multi-Cloud Scaling

### AWS Auto Scaling Group
```bash
# Create launch template
aws ec2 create-launch-template \
  --launch-template-name fedora-pop-template \
  --launch-template-data '{
    "ImageId":"ami-xxxxx",
    "InstanceType":"t3.medium",
    "KeyName":"my-key",
    "Monitoring":{"Enabled":true}
  }'

# Create auto-scaling group
aws autoscaling create-auto-scaling-group \
  --auto-scaling-group-name fedora-pop-asg \
  --launch-template LaunchTemplateName=fedora-pop-template \
  --min-size 1 \
  --max-size 10 \
  --desired-capacity 3 \
  --availability-zones us-east-1a us-east-1b us-east-1c

# Configure scaling policies
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name fedora-pop-asg \
  --policy-name scale-up \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration '{
    "TargetValue":70.0,
    "PredefinedMetricSpecification":{
      "PredefinedMetricType":"ASGAverageCPUUtilization"
    }
  }'
```

### GCP Instance Group Manager
```bash
# Create instance group manager
gcloud compute instance-groups managed create fedora-pop-igm \
  --base-instance-name=fedora-pop \
  --template=fedora-pop-template \
  --size=3 \
  --zone=us-central1-a

# Configure autoscaling
gcloud compute instance-groups managed set-autoscaling fedora-pop-igm \
  --max-num-replicas=10 \
  --target-cpu-utilization=0.75 \
  --zone=us-central1-a

# Configure instance health checks
gcloud compute health-checks create http fedora-pop-health-check \
  --port=80 \
  --request-path=/health
```

### Azure Virtual Machine Scale Set
```bash
# Create VMSS
az vmss create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vmss \
  --image /subscriptions/SUBSCRIPTION_ID/resourceGroups/GROUP/providers/Microsoft.Compute/images/IMAGE_NAME \
  --instance-count 3 \
  --vm-sku Standard_B2s

# Configure autoscale rules
az monitor autoscale create \
  --resource-group fedora-pop-cloud \
  --resource fedora-pop-vmss \
  --resource-type "Microsoft.Compute/virtualMachineScaleSets" \
  --name fedora-pop-autoscale \
  --min-count 1 \
  --max-count 10 \
  --count 3

# Add rule: scale up when CPU > 75%
az monitor autoscale rule create \
  --resource-group fedora-pop-cloud \
  --autoscale-name fedora-pop-autoscale \
  --condition "Percentage CPU > 75 avg 5m 1 times" \
  --scale out 1
```

---

## Infrastructure as Code

### Terraform (AWS)
```hcl
# main.tf
provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "fedora_pop" {
  ami                    = "ami-xxxxx"
  instance_type          = "t3.medium"
  key_name               = aws_key_pair.deployer.key_name
  monitoring             = true
  iam_instance_profile   = aws_iam_instance_profile.fedora_pop.name
  vpc_security_group_ids = [aws_security_group.fedora_pop.id]

  tags = {
    Name = "fedora-pop-01"
    OS   = "Fedora-Pop Cloud 45"
  }
}

resource "aws_autoscaling_group" "fedora_pop" {
  name                = "fedora-pop-asg"
  launch_template {
    id      = aws_launch_template.fedora_pop.id
    version = "$Latest"
  }
  min_size         = 1
  max_size         = 10
  desired_capacity = 3
  vpc_zone_identifier = data.aws_subnets.default.ids

  target_group_arns = [aws_lb_target_group.fedora_pop.arn]

  tag {
    key                 = "Name"
    value               = "fedora-pop-asg"
    propagate_at_launch = true
  }
}
```

### Terraform (GCP)
```hcl
# main.tf
provider "google" {
  project = "PROJECT_ID"
  region  = "us-central1"
}

resource "google_compute_instance" "fedora_pop" {
  name         = "fedora-pop-01"
  machine_type = "n2-standard-2"
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "projects/PROJECT_ID/global/images/fedora-pop-cloud"
      size  = 10
      type  = "pd-ssd"
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }

  metadata = {
    startup-script = file("startup.sh")
  }

  tags = ["fedora-pop-cloud"]
}

resource "google_compute_instance_group_manager" "fedora_pop" {
  name               = "fedora-pop-igm"
  base_instance_name = "fedora-pop"
  zone               = "us-central1-a"
  target_size        = 3

  version {
    instance_template = google_compute_instance_template.fedora_pop.id
  }
}
```

### Terraform (Azure)
```hcl
# main.tf
provider "azurerm" {
  features {}
  subscription_id = "SUBSCRIPTION_ID"
}

resource "azurerm_resource_group" "fedora_pop" {
  name     = "fedora-pop-cloud"
  location = "East US"
}

resource "azurerm_virtual_machine_scale_set" "fedora_pop" {
  name                        = "fedora-pop-vmss"
  location                    = azurerm_resource_group.fedora_pop.location
  resource_group_name         = azurerm_resource_group.fedora_pop.name
  upgrade_policy_mode         = "Automatic"
  sku {
    name     = "Standard_B2s"
    tier     = "Standard"
    capacity = 3
  }

  storage_profile_image_reference {
    id = "/subscriptions/SUBSCRIPTION_ID/resourceGroups/GROUP/providers/Microsoft.Compute/images/IMAGE_NAME"
  }

  os_profile {
    computer_name_prefix = "fedora-pop-"
    admin_username       = "azureuser"
  }

  network_profile {
    name    = "fedora-pop-nic"
    primary = true
  }
}
```

---

## Performance Benchmarking

### AWS
```bash
# CPU Performance
# Launch g3.4xlarge (8 vCPU, 15 GB RAM) for benchmarking
time ./benchmark-cpu.sh
# Expected: ~8000 Mops on integer workload

# Network Performance  
iperf3 -s  # On receiver
iperf3 -c <receiver-ip> -t 60  
# Expected: 10 Gbps (between instances in same AZ)

# Storage Performance
fio --name=random-read --ioengine=libaio --iodepth=16 --rw=randread --bs=4k --direct=1 --size=1G --numjobs=4 --runtime=60
# Expected: 10,000-20,000 IOPS on GP3 SSD
```

### GCP
```bash
# CPU Performance
time python3 -c "sum(i*i for i in range(10**8))"
# Expected: 2-5 seconds on n2-standard-4

# Network Performance
gcloud compute ssh receiver --command="iperf3 -s"
gcloud compute ssh sender --command="iperf3 -c <receiver-ip> -t 60"
# Expected: 10 Gbps between instances in same region

# Storage Performance
# Persistent Disk (SSD): 15,000-30,000 IOPS
# Persistent Disk (Balanced): 3,000-6,000 IOPS
# Persistent Disk (Standard): 100-3,000 IOPS
```

### Azure
```bash
# CPU Performance
# Standard_D4s_v3: 4 vCPU, 16 GB RAM
time python3 -c "sum(i*i for i in range(10**8))"
# Expected: 2-5 seconds

# Network Performance
iperf3 -s  # On receiver
iperf3 -c <receiver-ip> -t 60
# Expected: 1-10 Gbps depending on VM size

# Storage Performance
# Premium SSD: 5,000-20,000 IOPS
# Standard SSD: 500-2,000 IOPS
# Standard HDD: 100-500 IOPS
```

---

## Troubleshooting

### SSH Access Issues
```bash
# AWS
aws ec2-instance-connect send-ssh-public-key \
  --os-user ec2-user \
  --instance-id i-xxxxx \
  --ssh-public-key-file ~/.ssh/id_rsa.pub

# GCP
gcloud compute instances describe my-instance --zone=us-central1-a --format='get(networkInterfaces[0].networkIP)'
gcloud compute ssh my-instance --zone=us-central1-a --verbose

# Azure
az vm show -d --resource-group fedora-pop-cloud --name fedora-pop-01 --query publicIps
# If SSH fails: Use Serial Console
az vm serial-console connect --resource-group fedora-pop-cloud --name fedora-pop-01
```

### Cloud-Init Issues
```bash
# Check cloud-init status
cloud-init status --long

# View logs
sudo tail -f /var/log/cloud-init-output.log
sudo tail -f /var/log/cloud-init.log

# Re-run cloud-init
sudo cloud-init clean --logs --seed
sudo cloud-init init --local
sudo cloud-init init
sudo cloud-init modules --mode config
sudo cloud-init modules --mode final
```

### Performance Issues
```bash
# Check CPU usage
top -b -n 1 | head -15
htop

# Check memory
free -h
vmstat 1 10

# Check disk I/O
iostat -x 1 10
iotop -b -n 1

# Check network
iftop -n
netstat -tuln
```

---

## References

- **AWS**: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/
- **GCP**: https://cloud.google.com/docs/compute
- **Azure**: https://learn.microsoft.com/en-us/azure/virtual-machines/
- **cloud-init**: https://cloud-init.io/docs/
- **Terraform**: https://www.terraform.io/docs/

