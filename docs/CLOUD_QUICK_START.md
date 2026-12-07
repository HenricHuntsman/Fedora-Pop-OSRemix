# Cloud Build Quick Reference

## Prerequisites

### All Cloud Providers
```bash
# Install system dependencies
sudo dnf install -y \
  lorax \
  qemu-img \
  tar \
  gzip

# Install cloud CLIs
sudo dnf install -y aws-cli azure-cli google-cloud-sdk
```

### AWS
```bash
# Configure AWS credentials
aws configure

# Verify authentication
aws sts get-caller-identity
```

### GCP
```bash
# Install gcloud CLI
curl https://sdk.cloud.google.com | bash

# Authenticate
gcloud auth login

# Set default project
gcloud config set project PROJECT_ID

# Verify authentication
gcloud auth list --filter=status:ACTIVE
```

### Azure
```bash
# Install Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Authenticate
az login

# Verify authentication
az account show

# List subscriptions
az account list --output table
```

---

## Build Cloud Images

### Quick Build (All Clouds)

```bash
# Build AWS AMI
./scripts/build-aws-ami.sh --region=us-east-1

# Build GCP Image
./scripts/build-gcp-image.sh --project=PROJECT_ID

# Build Azure VHD
./scripts/build-azure-image.sh --subscription-id=SUBSCRIPTION_ID
```

### Build in Container (Optional)

```bash
# Docker
docker run -it --rm \
  -v $(pwd):/workspace \
  -v ~/.aws:/root/.aws \
  -v ~/.config/gcloud:/root/.config/gcloud \
  -v ~/.azure:/root/.azure \
  -e AWS_REGION=us-east-1 \
  -e PROJECT_ID=PROJECT_ID \
  -e SUBSCRIPTION_ID=SUBSCRIPTION_ID \
  fedora:45 bash

# Inside container
cd /workspace
./scripts/build-aws-ami.sh
./scripts/build-gcp-image.sh
./scripts/build-azure-image.sh
```

---

## Deploy Cloud Images

### AWS Launch

```bash
# Using AWS CLI
aws ec2 run-instances \
  --image-id ami-xxxxx \
  --instance-type t3.medium \
  --region us-east-1 \
  --security-groups default \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=fedora-pop-01}]'

# Using boto3 (Python)
import boto3
ec2 = boto3.client('ec2', region_name='us-east-1')
response = ec2.run_instances(
    ImageId='ami-xxxxx',
    MinCount=1,
    MaxCount=1,
    InstanceType='t3.medium'
)
```

### GCP Launch

```bash
# Using gcloud CLI
gcloud compute instances create fedora-pop-01 \
  --image-family=fedora-pop-cloud \
  --image-project=PROJECT_ID \
  --machine-type=n2-standard-2 \
  --zone=us-central1-a \
  --boot-disk-size=10GB

# Using Google Cloud Python SDK
from google.cloud import compute_v1
instances_client = compute_v1.InstancesClient()
image_response = compute_v1.Operation()
```

### Azure Launch

```bash
# Using Azure CLI
az vm create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01 \
  --image /subscriptions/SUBSCRIPTION_ID/resourceGroups/GROUP/providers/Microsoft.Compute/images/IMAGE_NAME \
  --size Standard_B2s \
  --admin-username azureuser \
  --ssh-key-values ~/.ssh/id_rsa.pub

# Using Azure Python SDK
from azure.identity import DefaultAzureCredential
from azure.mgmt.compute import ComputeManagementClient
```

---

## SSH Access

### AWS
```bash
# Get public IP
aws ec2 describe-instances \
  --instance-ids i-xxxxx \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text

# SSH
ssh -i /path/to/key.pem ec2-user@<public-ip>

# Or use EC2 Instance Connect (AWS systems manager)
aws ec2-instance-connect send-ssh-public-key \
  --os-user ec2-user \
  --instance-id i-xxxxx \
  --ssh-public-key-file ~/.ssh/id_rsa.pub
```

### GCP
```bash
# SSH directly (gcloud handles auth)
gcloud compute ssh fedora-pop-01 --zone=us-central1-a

# Or get public IP and SSH manually
gcloud compute instances describe fedora-pop-01 \
  --zone=us-central1-a \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)'

ssh -i ~/.ssh/google_compute_engine <user>@<public-ip>
```

### Azure
```bash
# Get public IP
az vm show -d \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01 \
  --query publicIps \
  --output tsv

# SSH
ssh -i ~/.ssh/id_rsa azureuser@<public-ip>

# Or use Azure Serial Console (if VM won't boot)
az serial-console connect \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01
```

---

## Common Operations

### Update System
```bash
ssh user@<ip>
sudo dnf update -y
sudo systemctl reboot
```

### Check cloud-init
```bash
# Status
cloud-init status --long

# Logs
sudo tail -f /var/log/cloud-init-output.log

# Re-run
sudo cloud-init clean --logs --seed
sudo cloud-init init --local
sudo cloud-init init
sudo cloud-init modules --mode config
sudo cloud-init modules --mode final
```

### Install Docker
```bash
sudo systemctl start docker
sudo systemctl enable docker
sudo docker run hello-world
```

### Install Kubernetes
```bash
sudo systemctl start kubelet
sudo systemctl enable kubelet
kubectl cluster-info
```

### Check Performance
```bash
# CPU
top -b -n 1 | head -10

# Memory
free -h

# Disk
df -h

# Network
iftop -n

# I/O
iostat -x 1 10
```

---

## Scaling

### AWS Auto Scaling Group
```bash
# Create ASG
aws autoscaling create-auto-scaling-group \
  --auto-scaling-group-name fedora-pop-asg \
  --launch-template LaunchTemplateName=fedora-pop-template \
  --min-size 1 \
  --max-size 10 \
  --desired-capacity 3 \
  --availability-zones us-east-1a us-east-1b

# Update capacity
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name fedora-pop-asg \
  --desired-capacity 5

# View ASG status
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names fedora-pop-asg
```

### GCP Instance Group Manager
```bash
# Create IGM
gcloud compute instance-groups managed create fedora-pop-igm \
  --base-instance-name=fedora-pop \
  --template=fedora-pop-template \
  --size=3 \
  --zone=us-central1-a

# Update size
gcloud compute instance-groups managed set-autoscaling fedora-pop-igm \
  --max-num-replicas=10 \
  --target-cpu-utilization=0.75 \
  --zone=us-central1-a

# View IGM status
gcloud compute instance-groups managed describe fedora-pop-igm \
  --zone=us-central1-a
```

### Azure VMSS
```bash
# Create VMSS
az vmss create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vmss \
  --image /subscriptions/SUBSCRIPTION_ID/resourceGroups/GROUP/providers/Microsoft.Compute/images/IMAGE_NAME \
  --instance-count 3 \
  --vm-sku Standard_B2s

# Update capacity
az vmss scale \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vmss \
  --new-capacity 5

# View VMSS status
az vmss list-instances \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vmss
```

---

## Troubleshooting

### SSH Not Working
```bash
# Check security group (AWS)
aws ec2 describe-security-groups --group-ids sg-xxxxx

# Check firewall rules (GCP)
gcloud compute firewall-rules list --filter="network:default"

# Check NSG rules (Azure)
az network nsg rule list \
  --resource-group fedora-pop-cloud \
  --nsg-name fedora-pop-nsg
```

### Instance Not Responding
```bash
# Check status
# AWS
aws ec2 describe-instance-status --instance-ids i-xxxxx

# GCP
gcloud compute instances describe fedora-pop-01 --zone=us-central1-a

# Azure
az vm get-instance-view \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01
```

### View System Logs
```bash
# AWS
aws ec2 get-console-output --instance-id i-xxxxx

# GCP
gcloud compute instances get-serial-port-output fedora-pop-01 --zone=us-central1-a

# Azure
az serial-console connect \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-01
```

---

## Cost Estimation Tools

### AWS Pricing Calculator
https://calculator.aws/

### GCP Pricing Calculator
https://cloud.google.com/products/calculator

### Azure Pricing Calculator
https://azure.microsoft.com/en-us/pricing/calculator/

### Manual Calculation
```bash
# AWS: t3.medium (730 hours/month) + 5GB EBS GP3 (3000 IOPS)
# Monthly: (0.0416 * 730) + 0.50 + (0.015 * 3000 / 1000 * 730 / 730)
#        = 30.37 + 0.50 + 45.00 = ~$75.87/month

# GCP: n2-standard-2 (730 hours/month) + 10GB SSD
# Monthly: (0.0996 * 730) + (0.17 * 10)
#        = 72.74 + 1.70 = ~$74.44/month

# Azure: Standard_B2s (730 hours/month) + 10GB Premium SSD
# Monthly: (0.048 * 730) + 1.23
#        = 35.04 + 1.23 = ~$36.27/month
```

---

## Documentation

- **AWS**: docs/CLOUD_DEPLOYMENT.md (AWS section)
- **GCP**: docs/CLOUD_DEPLOYMENT.md (GCP section)
- **Azure**: docs/CLOUD_DEPLOYMENT.md (Azure section)
- **Kickstart**: kickstart/fedora-pop-cloud.ks
- **Build Scripts**: scripts/build-{aws,gcp,azure}-*.sh
- **CI/CD**: .github/workflows/cloud-build.yml

---

## Support & Resources

### Official Documentation
- AWS EC2: https://docs.aws.amazon.com/ec2/
- GCP Compute Engine: https://cloud.google.com/compute/docs
- Azure VMs: https://docs.microsoft.com/en-us/azure/virtual-machines/
- cloud-init: https://cloud-init.io/docs/

### Community
- Fedora Project: https://www.fedoraproject.org/
- Reddit: r/Fedora, r/aws, r/gcp, r/azure
- Stack Overflow: Tags: amazon-ec2, google-cloud-platform, azure-vm

### Support Contacts
- AWS Support: https://console.aws.amazon.com/support/
- GCP Support: https://cloud.google.com/support
- Azure Support: https://azure.microsoft.com/en-us/support/options/
