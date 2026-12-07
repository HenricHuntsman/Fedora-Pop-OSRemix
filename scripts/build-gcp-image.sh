#!/bin/bash
# Build GCP Image from Fedora-Pop Cloud image
# Usage: ./scripts/build-gcp-image.sh [--project=PROJECT_ID] [--bucket=BUCKET] [--register]

set -euo pipefail

# Configuration
KICKSTART="${1:-kickstart/fedora-pop-cloud.ks}"
PROJECT_ID="${PROJECT_ID:-}"
GCP_BUCKET="${GCP_BUCKET:-fedora-pop-cloud-builds}"
BUILD_DIR="build/gcp"
OUTPUT_IMAGE="$BUILD_DIR/fedora-pop-cloud.raw"
IMAGE_TAR="$BUILD_DIR/fedora-pop-cloud.tar.gz"
IMAGE_NAME="fedora-pop-cloud-$(date +%Y%m%d-%H%M%S | tr '_' '-')"
IMPORT_IMAGE_NAME="fedora-pop-cloud-import-$(date +%s)"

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
command -v gcloud &>/dev/null || { log_error "gcloud CLI not found"; exit 1; }
command -v lorax &>/dev/null || { log_error "lorax not found"; exit 1; }
command -v tar &>/dev/null || { log_error "tar not found"; exit 1; }
command -v gsutil &>/dev/null || { log_error "gsutil not found"; exit 1; }

# Verify gcloud is configured
gcloud auth list --filter=status:ACTIVE --format='value(account)' &>/dev/null || {
    log_error "gcloud not authenticated. Run: gcloud auth login"
    exit 1
}

# Get project ID if not provided
if [ -z "$PROJECT_ID" ]; then
    PROJECT_ID=$(gcloud config get-value project 2>/dev/null) || {
        log_error "No GCP project configured. Run: gcloud config set project PROJECT_ID"
        exit 1
    }
fi

log_info "Using GCP project: $PROJECT_ID"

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

# Step 4: Create GCP-compatible tar.gz
log_info "Creating GCP-compatible tar.gz..."
if [ ! -f "$IMAGE_TAR" ]; then
    tar --format=gnu -czf "$IMAGE_TAR" "$OUTPUT_IMAGE"
    log_info "GCP image tar created: $IMAGE_TAR"
    log_info "Size: $(du -h "$IMAGE_TAR" | cut -f1)"
fi

# Step 5: Create GCS bucket (if needed)
log_info "Ensuring GCS bucket exists..."
if ! gsutil ls "gs://$GCP_BUCKET" &>/dev/null; then
    log_warn "Creating GCS bucket: $GCP_BUCKET"
    gsutil mb \
        -p "$PROJECT_ID" \
        -l us-central1 \
        -b on \
        "gs://$GCP_BUCKET" || log_warn "Bucket may already exist"
fi

# Step 6: Upload to GCS
log_info "Uploading image to GCS..."
gsutil -m cp \
    -Z \
    -n \
    "$IMAGE_TAR" \
    "gs://$GCP_BUCKET/$IMAGE_NAME.tar.gz"
log_info "Image uploaded: gs://$GCP_BUCKET/$IMAGE_NAME.tar.gz"

# Step 7: Create GCP Image from uploaded file
log_info "Creating GCP image..."
gcloud compute images create "$IMAGE_NAME" \
    --project="$PROJECT_ID" \
    --source-uri="gs://$GCP_BUCKET/$IMAGE_NAME.tar.gz" \
    --architecture=x86-64 \
    --description="Fedora-Pop Cloud Remix 45 (AI/ML, containers, dev tools)" \
    --labels="project=fedora-pop,type=cloud,version=45,date=$(date +%Y-%m-%d)" \
    --family="fedora-pop-cloud" \
    --no-require-csek-key-create || {
    log_warn "Image creation initiated asynchronously. Check GCP Console."
}

log_info "GCP image creation initiated: $IMAGE_NAME"

# Step 8: Wait for image to be ready (optional)
log_info "Waiting for image to be READY..."
max_attempts=60
attempt=0
while [ $attempt -lt $max_attempts ]; do
    status=$(gcloud compute images describe "$IMAGE_NAME" \
        --project="$PROJECT_ID" \
        --format='value(status)' 2>/dev/null || echo "PENDING")
    
    if [ "$status" = "READY" ]; then
        log_info "Image is READY!"
        break
    fi
    
    log_info "Status: $status (attempt $((attempt+1))/$max_attempts)"
    sleep 10
    ((attempt++))
done

if [ "$status" != "READY" ]; then
    log_warn "Image creation still in progress. Check status with:"
    echo "gcloud compute images describe $IMAGE_NAME --project=$PROJECT_ID"
fi

# Step 9: GCP-specific configuration
log_info "Applying GCP-specific configuration..."

# Create startup script template
cat > gcp-startup-script.sh <<'STARTUP'
#!/bin/bash
# GCP Fedora-Pop Cloud startup script
# This script runs on first boot

set -euo pipefail
exec > >(tee /var/log/gcp-startup.log)
exec 2>&1

echo "[$(date)] GCP Fedora-Pop Cloud initialization starting..."

# Wait for cloud-init to complete
cloud-init status --wait --long

# Update system
dnf update -y

# Configure gcloud CLI
if ! gcloud auth list --filter=status:ACTIVE &>/dev/null; then
    gcloud auth application-default login || true
fi

# Configure Google Cloud Ops Agent (logging & monitoring)
if command -v google-cloud-ops-agent-fluent-bit &>/dev/null; then
    systemctl start google-cloud-ops-agent-fluent-bit
    systemctl enable google-cloud-ops-agent-fluent-bit
fi

# Enable OS Login if configured via metadata
if curl -s http://metadata.google.internal/computeMetadata/v1/instance/guest-attributes/oslogin/authenticate-users -H "Metadata-Flavor: Google" | grep -q true; then
    echo "OS Login is enabled"
fi

# Configure Docker for GCP
systemctl start docker
systemctl enable docker

# Configure Kubernetes if needed
if systemctl list-units --all | grep -q kubelet; then
    systemctl start kubelet
    systemctl enable kubelet
fi

# Configure persistent storage (if attached)
if [ -e /dev/sdb ]; then
    # Format and mount second disk
    mkfs.ext4 /dev/sdb || true
    mkdir -p /mnt/data
    mount /dev/sdb /mnt/data
    echo "/dev/sdb /mnt/data ext4 defaults 0 0" >> /etc/fstab
fi

# Enable Cloud Monitoring
if command -v google-cloud-ops-agent &>/dev/null; then
    systemctl enable google-cloud-ops-agent
    systemctl start google-cloud-ops-agent
fi

echo "[$(date)] GCP initialization completed"
STARTUP

chmod +x gcp-startup-script.sh

# Step 10: Create instance template
log_info "Creating GCP Instance Template..."
cat > gcp-instance-template.yaml <<'TEMPLATE'
---
apiVersion: compute.cnrm.cloud.google.com/v1beta1
kind: ComputeInstanceTemplate
metadata:
  name: fedora-pop-cloud
spec:
  machineType: n2-standard-2
  sourceImage: global/images/PLACEHOLDER_IMAGE_NAME
  bootDiskSizeGb: 10
  bootDiskType: pd-ssd
  disks:
    - autoDelete: true
      boot: true
      type: PERSISTENT
      initializeParams:
        diskSizeGb: 10
        diskType: zones/us-central1-a/diskTypes/pd-ssd
  metadata:
    items:
      - key: startup-script
        value: |
          #!/bin/bash
          dnf update -y
          systemctl start docker
  tags:
    items:
      - fedora-pop-cloud
  labels:
    project: fedora-pop
    type: cloud
  networkInterfaces:
    - network: global/networks/default
      accessConfigs:
        - name: External NAT
          type: ONE_TO_ONE_NAT
  serviceAccounts:
    - email: default@PROJECT_ID.iam.gserviceaccount.com
      scopes:
        - https://www.googleapis.com/auth/cloud-platform
  guestAccelerators: []
  scheduling:
    preemptible: false
    onHostMaintenance: MIGRATE
    automaticRestart: true
TEMPLATE

# Step 11: Create instance group template
cat > gcp-instance-group.yaml <<'IGT'
---
apiVersion: compute.cnrm.cloud.google.com/v1beta1
kind: ComputeInstanceGroupManager
metadata:
  name: fedora-pop-cloud-igm
spec:
  baseInstanceName: fedora-pop-cloud
  instanceTemplate:
    name: fedora-pop-cloud
  targetSize: 1
  zone: us-central1-a
  updatePolicy:
    type: PROACTIVE
    minimalAction: RESTART
    maxSurge:
      fixed: 1
    maxUnavailable:
      percent: 0
  autoHealingPolicies:
    - healthCheck:
        name: fedora-pop-cloud-hc
      initialDelaySec: 300
IGT

# Step 12: Documentation
log_info "Creating GCP deployment documentation..."
cat > GCP_DEPLOYMENT.md <<'DOCS'
# GCP Fedora-Pop Cloud Deployment Guide

## Overview
Fedora-Pop Cloud is a minimal, cloud-optimized Linux image with:
- Containerization: Docker, Podman, Kubernetes
- Cloud tools: gcloud CLI, google-cloud-sdk, google-compute-engine
- Development: Python, Node.js, Rust, Go, C/C++, Java
- AI/ML: PyTorch, TensorFlow, CUDA support
- Monitoring: Cloud Logging, Cloud Monitoring integration

## Deployment Steps

### 1. Create Compute Instance
```bash
gcloud compute instances create my-instance \
  --image-family=fedora-pop-cloud \
  --image-project=PROJECT_ID \
  --machine-type=n2-standard-2 \
  --zone=us-central1-a \
  --boot-disk-size=10GB \
  --boot-disk-type=pd-ssd \
  --metadata-from-file startup-script=gcp-startup-script.sh
```

### 2. Connect via SSH
```bash
gcloud compute ssh my-instance --zone=us-central1-a
# or use Cloud Shell (browser-based, no SSH needed)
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

## Pricing (US Central 1 - On Demand)
- n1-standard-1: $0.0475/hour (~$34.68/month)
- n2-standard-2: $0.0996/hour (~$72.76/month)
- e2-medium: $0.0334/hour (~$24.41/month)
- c2-standard-4: $0.1900/hour (~$138.80/month)
- n1-highmem-2: $0.1184/hour (~$86.53/month)
- n1-highcpu-2: $0.0945/hour (~$69.07/month)
- TPU v3-8: $8.00/hour (~$5,840/month)
- GPU (NVIDIA T4): +$0.35/hour (~$255/month)
- GPU (NVIDIA L4): +$0.70/hour (~$511/month)
- GPU (NVIDIA H100): +$2.70/hour (~$1,972/month)

## Cost Optimization
- Use Committed Use Discounts: 1-year (25% off) or 3-year (60% off)
- Use Preemptible VMs: up to 90% discount (but can be interrupted)
- Use Spot VMs: even lower than Preemptible (best effort)
- Budget alerts: Set up spending alerts in GCP Console
- Right-size instances: Use Compute Engine recommendations
- Auto-scaling: Configure MIGs to scale down during off-hours

## Security
- Enable OS Login: `gcloud compute instances create ... --enable-oslogin`
- Restrict SSH access via firewall rules
- Use service accounts with minimal IAM roles
- Enable Cloud Audit Logs for all API calls
- Use VPC Service Controls to restrict data exfiltration
- Enable Secure Boot and UEFI firmware verification

## Monitoring
```bash
# View CPU metrics
gcloud monitoring time-series list \
  --filter='resource.type="gce_instance"'

# View logs
gcloud logging read "resource.type=gce_instance" --limit 50

# Create custom dashboard
gcloud monitoring dashboards create --config-from-file=dashboard.json
```

## Scaling
```bash
# Create instance group
gcloud compute instance-groups managed create fedora-pop-igm \
  --base-instance-name=fedora-pop \
  --template=fedora-pop-cloud \
  --size=1 \
  --zone=us-central1-a

# Auto-scale based on CPU
gcloud compute instance-groups managed set-autoscaling fedora-pop-igm \
  --max-num-replicas=10 \
  --target-cpu-utilization=0.75 \
  --zone=us-central1-a
```

## Troubleshooting
- Check startup script logs: `sudo tail -f /var/log/gcp-startup.log`
- SSH issues: Use `gcloud compute ssh` with verbose flag
- Performance: Check Cloud Monitoring dashboards
- Disk space: Check with `df -h`, expand boot disk if needed

DOCS

# Step 13: Summary
cd - > /dev/null
log_info "GCP image build completed!"
log_info "Build directory: $(cd "$BUILD_DIR"; pwd)"
log_info "Output image: $(cd "$BUILD_DIR"; pwd)/$OUTPUT_IMAGE"
log_info "GCS path: gs://$GCP_BUCKET/$IMAGE_NAME.tar.gz"
log_info "GCP Image: $IMAGE_NAME"
log_info ""
log_info "Next steps:"
log_info "1. Verify image status: gcloud compute images describe $IMAGE_NAME --project=$PROJECT_ID"
log_info "2. Launch instance: gcloud compute instances create ... --image-family=fedora-pop-cloud"
log_info "3. Test connectivity: gcloud compute ssh <instance-name>"
log_info ""
log_info "Documentation saved: $(cd "$BUILD_DIR"; pwd)/GCP_DEPLOYMENT.md"
log_info "Startup script: $(cd "$BUILD_DIR"; pwd)/gcp-startup-script.sh"
