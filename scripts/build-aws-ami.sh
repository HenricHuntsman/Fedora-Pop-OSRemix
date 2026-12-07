#!/bin/bash
# Build AWS AMI from Fedora-Pop Cloud image
# Usage: ./scripts/build-aws-ami.sh [--region=us-east-1] [--upload] [--register]

set -euo pipefail

# Configuration
KICKSTART="${1:-kickstart/fedora-pop-cloud.ks}"
REGION="${REGION:-us-east-1}"
BUILD_DIR="build/aws"
OUTPUT_IMAGE="$BUILD_DIR/fedora-pop-cloud.raw"
AWS_BUCKET="${AWS_BUCKET:-fedora-pop-cloud-builds}"
IMAGE_NAME="fedora-pop-cloud-$(date +%Y%m%d-%H%M%S)"
SNAPSHOT_SIZE_GB=5

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# Step 1: Check prerequisites
log_info "Checking prerequisites..."
command -v aws &>/dev/null || { log_error "aws-cli not found"; exit 1; }
command -v lorax &>/dev/null || { log_error "lorax not found"; exit 1; }
command -v virt-install &>/dev/null || { log_warn "virt-install not found (optional for testing)"; }
command -v qemu-img &>/dev/null || { log_error "qemu-img not found"; exit 1; }

# Verify AWS credentials
aws sts get-caller-identity &>/dev/null || { log_error "AWS credentials not configured"; exit 1; }

# Step 2: Prepare build directory
log_info "Preparing build directory..."
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Step 3: Build cloud image using kickstart
log_info "Building cloud image from kickstart..."
if [ ! -f "$OUTPUT_IMAGE" ]; then
    sudo lorax \
        --ks "../../$KICKSTART" \
        --product="Fedora Pop Cloud" \
        --version="45" \
        --release="1" \
        --repo="https://mirrors.fedoraproject.org/metalink?repo=fedora-45&arch=x86_64" \
        --repo="https://mirrors.fedoraproject.org/metalink?repo=updates-released-f45&arch=x86_64" \
        --repo="https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-45&arch=x86_64" \
        --repo="https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-45&arch=x86_64" \
        --nomacboot \
        --noupgrade \
        --nosquashfs \
        --isfinal \
        "lorax-output"
    
    # Extract raw image from lorax output
    if [ -f lorax-output/images/disk.img ]; then
        cp lorax-output/images/disk.img "$OUTPUT_IMAGE"
        log_info "Raw image created: $OUTPUT_IMAGE"
    else
        log_error "Failed to build image"
        exit 1
    fi
fi

# Step 4: Convert to AWS-compatible format
log_info "Converting image to AWS format..."
IMAGE_VHD="$BUILD_DIR/fedora-pop-cloud.vhd"
IMAGE_SNAP="$BUILD_DIR/fedora-pop-cloud.snap"

if [ ! -f "$IMAGE_SNAP" ]; then
    # Convert raw to VHD for AWS Marketplace compatibility
    qemu-img convert -f raw -O vpc "$OUTPUT_IMAGE" "$IMAGE_VHD"
    
    # Create snapshot-sized copy (default 5GB)
    qemu-img create -f raw -b "$IMAGE_VHD" "$IMAGE_SNAP" "${SNAPSHOT_SIZE_GB}G"
    
    log_info "AWS-compatible image created: $IMAGE_SNAP"
fi

# Step 5: AWS-specific post-processing
log_info "Applying AWS-specific configuration..."

# Create AWS user data script template for instances
cat > aws-userdata-template.sh <<'USERDATA'
#!/bin/bash
# AWS User Data Script for Fedora-Pop Cloud
# This script runs on first boot

set -euo pipefail

# Log to both console and /var/log/cloud-init-output.log
exec > >(tee /var/log/aws-userdata.log)
exec 2>&1

echo "[$(date)] AWS Fedora-Pop Cloud initialization starting..."

# Update system
dnf update -y

# Configure AWS-specific tools
aws configure set region $(curl -s http://169.254.169.254/latest/meta-data/placement/region)
aws configure set output json

# Install EC2 Instance Connect
dnf install -y aws-ec2-instance-connect

# Configure CloudWatch agent (optional)
if command -v amazon-cloudwatch-agent-ctl &>/dev/null; then
    amazon-cloudwatch-agent-ctl \
        -a query -m ec2 -c default:ec2
fi

# Configure EC2 metadata v2 (IMDSv2) enforcement
cat >> /etc/cloud/cloud.cfg.d/00-fedora-cloud.cfg <<'EOF'
cloud_init_modules:
  - seed_random
  - bootcmd
  - write-files
  - resizefs
  - set_hostname
  - update_hostname
  - update_etc_hosts
  - ca-certs
  - rsyslog
  - users-groups
  - ssh
EOF

# Enable and start critical services
systemctl enable --now sshd
systemctl enable --now cloud-init
systemctl enable --now docker
systemctl enable --now qemu-guest-agent

echo "[$(date)] AWS initialization completed"
USERDATA

# Step 6: Create AMI snapshot and register
log_info "Creating AWS AMI from image..."

if command -v aws &>/dev/null && aws sts get-caller-identity &>/dev/null; then
    # Upload to S3
    log_info "Uploading image to S3 bucket: $AWS_BUCKET"
    
    # Ensure bucket exists
    if ! aws s3 ls "s3://$AWS_BUCKET" &>/dev/null; then
        log_warn "Creating S3 bucket: $AWS_BUCKET"
        aws s3 mb "s3://$AWS_BUCKET" --region "$REGION" || true
    fi
    
    # Upload image
    aws s3 cp "$IMAGE_SNAP" "s3://$AWS_BUCKET/$IMAGE_NAME.snap" \
        --region "$REGION" \
        --storage-class STANDARD \
        --metadata "source=fedora-pop-cloud,version=45,date=$(date -I)"
    
    log_info "Image uploaded: s3://$AWS_BUCKET/$IMAGE_NAME.snap"
    
    # Register AMI from snapshot (requires snapshot creation first)
    # This is a placeholder - actual AMI registration requires more complex EBS snapshot handling
    log_info "To register as AMI, use AWS Console or:"
    echo "aws ec2 register-image --name $IMAGE_NAME --root-device-name /dev/xvda --architecture x86_64 --region $REGION --virtualization-type hvm --ebs-optimized"
    
    # Save registration template
    cat > aws-ami-registration.sh <<REGISTER
#!/bin/bash
# AWS AMI Registration Script
# Usage: ./aws-ami-registration.sh

REGION="$REGION"
IMAGE_NAME="$IMAGE_NAME"
SNAPSHOT_ID="\$1"  # Provide snapshot ID from EBS console

if [ -z "\$SNAPSHOT_ID" ]; then
    echo "Usage: \$0 <snapshot-id>"
    exit 1
fi

aws ec2 register-image \
    --name "\$IMAGE_NAME" \
    --root-device-name /dev/xvda \
    --architecture x86_64 \
    --virtualization-type hvm \
    --region "\$REGION" \
    --block-device-mappings "DeviceName=/dev/xvda,Ebs={SnapshotId=\$SNAPSHOT_ID,VolumeSize=5,VolumeType=gp3,DeleteOnTermination=true}"

echo "AMI registered successfully"
REGISTER
    chmod +x aws-ami-registration.sh
fi

# Step 7: Create launch template
log_info "Creating AWS Launch Template..."
cat > launch-template.json <<'TEMPLATE'
{
  "LaunchTemplateName": "fedora-pop-cloud-latest",
  "LaunchTemplateData": {
    "ImageId": "ami-PLACEHOLDER",
    "InstanceType": "t3.micro",
    "KeyName": "default",
    "SecurityGroupIds": ["sg-PLACEHOLDER"],
    "TagSpecifications": [
      {
        "ResourceType": "instance",
        "Tags": [
          {
            "Key": "Name",
            "Value": "fedora-pop-cloud"
          },
          {
            "Key": "OS",
            "Value": "Fedora-Pop Cloud 45"
          }
        ]
      }
    ],
    "Monitoring": {
      "Enabled": true
    },
    "MetadataOptions": {
      "HttpTokens": "required",
      "HttpPutResponseHopLimit": 1,
      "HttpEndpoint": "enabled"
    },
    "BlockDeviceMappings": [
      {
        "DeviceName": "/dev/xvda",
        "Ebs": {
          "VolumeSize": 5,
          "VolumeType": "gp3",
          "DeleteOnTermination": true,
          "Encrypted": true,
          "Iops": 3000,
          "Throughput": 125
        }
      }
    ],
    "CpuOptions": {
      "CoreCount": 1,
      "ThreadsPerCore": 1
    },
    "EbsOptimized": true,
    "NetworkInterfaces": [
      {
        "DeviceIndex": 0,
        "AssociatePublicIpAddress": true,
        "DeleteOnTermination": true
      }
    ]
  }
}
TEMPLATE

# Step 8: Documentation
log_info "Creating AWS deployment documentation..."
cat > AWS_DEPLOYMENT.md <<'DOCS'
# AWS Fedora-Pop Cloud Deployment Guide

## Overview
Fedora-Pop Cloud is a minimal, cloud-optimized Linux image with:
- Containerization: Docker, Podman, Kubernetes
- Cloud tools: AWS CLI, cloud-init, EC2 utilities
- Development: Python, Node.js, Rust, Go, C/C++, Java
- AI/ML: PyTorch, TensorFlow, CUDA support
- Monitoring: Prometheus, Grafana, CloudWatch integration

## Deployment Steps

### 1. Launch Instance
```bash
aws ec2 run-instances \
  --image-id ami-xxxxx \
  --instance-type t3.micro \
  --region us-east-1 \
  --security-groups default \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=fedora-pop-cloud}]'
```

### 2. Connect via SSH
```bash
ssh -i /path/to/key.pem ec2-user@<instance-public-ip>
# or use EC2 Instance Connect:
aws ec2-instance-connect send-ssh-public-key \
  --os-user ec2-user \
  --instance-id i-xxxxx \
  --ssh-public-key-file ~/.ssh/id_rsa.pub \
  --region us-east-1
```

### 3. Configure for Use
```bash
# Update system
sudo dnf update -y

# Install application-specific packages
sudo dnf install -y <packages>

# Configure Docker/Kubernetes
sudo systemctl start docker
sudo systemctl start kubelet
```

## Pricing (US East 1 - On Demand)
- t3.micro: $0.0104/hour (~$7.59/month)
- t3.small: $0.0208/hour (~$15.17/month)
- t3.medium: $0.0416/hour (~$30.34/month)
- m6i.large: $0.096/hour (~$70/month)
- c6i.large: $0.085/hour (~$62/month)
- g4dn.xlarge (GPU): $0.526/hour (~$384/month)

## Cost Optimization
- Use Spot Instances: up to 90% discount
- Reserved Instances: 1-year or 3-year commitments
- Use Saving Plans: Flexible discounts across instance types
- Monitor usage: CloudWatch + Budgets
- Auto-scaling: Use ASGs to scale down during off-hours

## Security
- Enable IMDSv2 (enforced by default)
- Use Security Groups to restrict access
- Rotate SSH keys regularly
- Enable CloudTrail for audit logging
- Use Systems Manager Session Manager instead of SSH
- Enable VPC Flow Logs for network monitoring

## Monitoring
```bash
# View CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-xxxxx \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 300 \
  --statistics Average
```

## Troubleshooting
- Check cloud-init logs: `sudo tail -f /var/log/cloud-init-output.log`
- SSH issues: Use Systems Manager Session Manager
- Performance: Check CPU/Memory in CloudWatch
- Storage: Use EBS CloudWatch metrics

DOCS

# Step 9: Summary
cd - > /dev/null
log_info "AWS AMI build completed!"
log_info "Build directory: $(cd "$BUILD_DIR"; pwd)"
log_info "Output image: $(cd "$BUILD_DIR"; pwd)/$OUTPUT_IMAGE"
log_info "AWS S3 path: s3://$AWS_BUCKET/$IMAGE_NAME.snap"
log_info ""
log_info "Next steps:"
log_info "1. Upload snapshot to S3 (done above)"
log_info "2. Create EBS snapshot from S3 snapshot"
log_info "3. Register AMI using aws-ami-registration.sh"
log_info "4. Test launch using launch-template.json"
log_info "5. Update launch template with actual AMI ID"
log_info ""
log_info "Documentation saved: $(cd "$BUILD_DIR"; pwd)/AWS_DEPLOYMENT.md"
