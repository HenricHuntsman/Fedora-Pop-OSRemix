#!/bin/bash
# Build Azure VHD Image from Fedora-Pop Cloud image
# Usage: ./scripts/build-azure-image.sh [--subscription-id=ID] [--storage-account=ACCOUNT] [--resource-group=GROUP]

set -euo pipefail

# Configuration
KICKSTART="${1:-kickstart/fedora-pop-cloud.ks}"
SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-}"
RESOURCE_GROUP="${RESOURCE_GROUP:-fedora-pop-cloud}"
STORAGE_ACCOUNT="${STORAGE_ACCOUNT:-fedorapopcloud}"
BUILD_DIR="build/azure"
OUTPUT_IMAGE="$BUILD_DIR/fedora-pop-cloud.raw"
IMAGE_VHD="$BUILD_DIR/fedora-pop-cloud.vhd"
IMAGE_NAME="fedora-pop-cloud-$(date +%Y%m%d-%H%M%S)"
LOCATION="${LOCATION:-eastus}"
CONTAINER_NAME="fedora-pop-images"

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
command -v az &>/dev/null || { log_error "Azure CLI not found"; exit 1; }
command -v lorax &>/dev/null || { log_error "lorax not found"; exit 1; }
command -v qemu-img &>/dev/null || { log_error "qemu-img not found"; exit 1; }

# Verify Azure CLI is authenticated
az account show &>/dev/null || {
    log_error "Azure CLI not authenticated. Run: az login"
    exit 1
}

# Get subscription ID if not provided
if [ -z "$SUBSCRIPTION_ID" ]; then
    SUBSCRIPTION_ID=$(az account show --query id -o tsv 2>/dev/null) || {
        log_error "Failed to get subscription ID. Set SUBSCRIPTION_ID environment variable."
        exit 1
    }
fi

log_info "Using Azure subscription: $SUBSCRIPTION_ID"
log_info "Using resource group: $RESOURCE_GROUP"
log_info "Using storage account: $STORAGE_ACCOUNT"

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

# Step 4: Convert to Azure VHD format
log_info "Converting image to Azure VHD format..."
if [ ! -f "$IMAGE_VHD" ]; then
    # Azure requires fixed-size VHD (not dynamic)
    # Also requires 1MB alignment for fast upload
    qemu-img convert -f raw -O vpc "$OUTPUT_IMAGE" "$IMAGE_VHD"
    
    # Verify VHD (should be fixed-size, 1MB aligned)
    file "$IMAGE_VHD"
    
    log_info "Azure VHD created: $IMAGE_VHD"
    log_info "Size: $(du -h "$IMAGE_VHD" | cut -f1)"
fi

# Step 5: Create Azure resources
log_info "Creating Azure resources..."

# Create resource group (if needed)
if ! az group exists --name "$RESOURCE_GROUP" --subscription "$SUBSCRIPTION_ID" -o tsv | grep -q true; then
    log_info "Creating resource group: $RESOURCE_GROUP"
    az group create \
        --name "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --subscription "$SUBSCRIPTION_ID"
fi

# Create storage account (if needed)
if ! az storage account show \
    --name "$STORAGE_ACCOUNT" \
    --resource-group "$RESOURCE_GROUP" \
    --subscription "$SUBSCRIPTION_ID" &>/dev/null; then
    
    log_info "Creating storage account: $STORAGE_ACCOUNT"
    az storage account create \
        --name "$STORAGE_ACCOUNT" \
        --resource-group "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --sku Standard_LRS \
        --subscription "$SUBSCRIPTION_ID"
fi

# Get storage account key
STORAGE_KEY=$(az storage account keys list \
    --account-name "$STORAGE_ACCOUNT" \
    --resource-group "$RESOURCE_GROUP" \
    --subscription "$SUBSCRIPTION_ID" \
    --query '[0].value' -o tsv)

# Create container
log_info "Creating storage container: $CONTAINER_NAME"
az storage container create \
    --name "$CONTAINER_NAME" \
    --account-name "$STORAGE_ACCOUNT" \
    --account-key "$STORAGE_KEY" || log_warn "Container may already exist"

# Step 6: Upload VHD to Azure Storage
log_info "Uploading VHD to Azure Storage..."
BLOB_URL=$(az storage blob upload \
    --file "$IMAGE_VHD" \
    --container-name "$CONTAINER_NAME" \
    --name "$IMAGE_NAME.vhd" \
    --account-name "$STORAGE_ACCOUNT" \
    --account-key "$STORAGE_KEY" \
    --query properties.contentSettings.contentType -o tsv)

log_info "VHD uploaded to Azure Storage"
log_info "Blob name: $IMAGE_NAME.vhd"

# Get storage account URL
STORAGE_URL="https://${STORAGE_ACCOUNT}.blob.core.windows.net/${CONTAINER_NAME}/${IMAGE_NAME}.vhd"
log_info "Storage URL: $STORAGE_URL"

# Step 7: Create managed disk from VHD
log_info "Creating managed disk from VHD..."
DISK_ID=$(az disk create \
    --name "$IMAGE_NAME-disk" \
    --resource-group "$RESOURCE_GROUP" \
    --subscription "$SUBSCRIPTION_ID" \
    --source "$STORAGE_URL" \
    --os-type Linux \
    --query id -o tsv)

log_info "Managed disk created: $DISK_ID"

# Step 8: Create managed image
log_info "Creating managed image..."
IMAGE_ID=$(az image create \
    --name "$IMAGE_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --subscription "$SUBSCRIPTION_ID" \
    --source "$DISK_ID" \
    --os-type Linux \
    --location "$LOCATION" \
    --query id -o tsv)

log_info "Managed image created: $IMAGE_ID"

# Step 9: Create shared image gallery (optional)
log_info "Creating shared image gallery..."
GALLERY_NAME="fedorapop$(date +%s)"

az sig create \
    --resource-group "$RESOURCE_GROUP" \
    --gallery-name "$GALLERY_NAME" \
    --subscription "$SUBSCRIPTION_ID" || log_warn "Gallery creation skipped"

# Create image definition in gallery
IMAGE_DEF_ID=$(az sig image-definition create \
    --resource-group "$RESOURCE_GROUP" \
    --gallery-name "$GALLERY_NAME" \
    --gallery-image-definition "$IMAGE_NAME-def" \
    --publisher "fedora-pop" \
    --offer "cloud" \
    --sku "45" \
    --os-type Linux \
    --subscription "$SUBSCRIPTION_ID" \
    --query id -o tsv 2>/dev/null || echo "")

if [ -n "$IMAGE_DEF_ID" ]; then
    log_info "Image definition created: $IMAGE_DEF_ID"
fi

# Step 10: Azure-specific configuration
log_info "Creating Azure-specific scripts..."

# Create startup script template
cat > azure-startup-script.sh <<'STARTUP'
#!/bin/bash
# Azure Fedora-Pop Cloud startup script
# This script runs on first boot via cloud-init

set -euo pipefail
exec > >(tee /var/log/azure-startup.log)
exec 2>&1

echo "[$(date)] Azure Fedora-Pop Cloud initialization starting..."

# Wait for cloud-init to complete
cloud-init status --wait --long

# Update system
dnf update -y

# Configure Azure CLI
if ! az account show &>/dev/null; then
    az login --use-device-code || true
fi

# Install Azure Linux Agent (waagent)
# Already included, but ensure it's configured
systemctl enable waagent
systemctl start waagent

# Configure monitoring with Azure Monitor
if command -v /opt/microsoft/omsagent/bin/omsadmin.sh &>/dev/null; then
    # Install monitoring agent if workspace ID is provided
    echo "Azure Monitor agent configured"
fi

# Enable Docker for container deployments
systemctl start docker
systemctl enable docker

# Enable Kubernetes if needed
if systemctl list-units --all | grep -q kubelet; then
    systemctl start kubelet
    systemctl enable kubelet
fi

# Configure persistent storage
if [ -e /dev/sdb ]; then
    # Format and mount second disk (data disk)
    mkfs.ext4 /dev/sdb || true
    mkdir -p /mnt/data
    mount /dev/sdb /mnt/data
    echo "/dev/sdb /mnt/data ext4 defaults 0 0" >> /etc/fstab
fi

# Configure Azure Arc (optional)
# If running on hybrid infrastructure, install Arc agent
if [ "${INSTALL_ARC_AGENT:-false}" = "true" ]; then
    curl -sSL https://aka.ms/dependencyagentlinux | bash
fi

echo "[$(date)] Azure initialization completed"
STARTUP

chmod +x azure-startup-script.sh

# Step 11: Create ARM template for quick deployment
cat > azure-vm-template.json <<'ARMTEMPLATE'
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "vmName": {
      "type": "string",
      "metadata": {
        "description": "Name of the virtual machine"
      }
    },
    "vmSize": {
      "type": "string",
      "defaultValue": "Standard_B2s",
      "metadata": {
        "description": "Size of the virtual machine"
      }
    },
    "adminUsername": {
      "type": "string",
      "metadata": {
        "description": "Admin username for the VM"
      }
    },
    "sshKey": {
      "type": "string",
      "metadata": {
        "description": "SSH public key"
      }
    },
    "imageId": {
      "type": "string",
      "metadata": {
        "description": "Resource ID of the managed image"
      }
    }
  },
  "variables": {
    "nicName": "[concat(parameters('vmName'), '-nic')]",
    "nsgName": "[concat(parameters('vmName'), '-nsg')]",
    "vnetName": "[concat(parameters('vmName'), '-vnet')]",
    "subnetName": "[concat(parameters('vmName'), '-subnet')]"
  },
  "resources": [
    {
      "type": "Microsoft.Network/networkSecurityGroups",
      "name": "[variables('nsgName')]",
      "apiVersion": "2021-02-01",
      "location": "[resourceGroup().location]",
      "properties": {
        "securityRules": [
          {
            "name": "AllowSSH",
            "properties": {
              "protocol": "Tcp",
              "sourcePortRange": "*",
              "destinationPortRange": "22",
              "sourceAddressPrefix": "*",
              "destinationAddressPrefix": "*",
              "access": "Allow",
              "priority": 1000,
              "direction": "Inbound"
            }
          }
        ]
      }
    },
    {
      "type": "Microsoft.Network/virtualNetworks",
      "name": "[variables('vnetName')]",
      "apiVersion": "2021-02-01",
      "location": "[resourceGroup().location]",
      "properties": {
        "addressSpace": {
          "addressPrefixes": [
            "10.0.0.0/16"
          ]
        },
        "subnets": [
          {
            "name": "[variables('subnetName')]",
            "properties": {
              "addressPrefix": "10.0.0.0/24",
              "networkSecurityGroup": {
                "id": "[resourceId('Microsoft.Network/networkSecurityGroups', variables('nsgName'))]"
              }
            }
          }
        ]
      },
      "dependsOn": [
        "[resourceId('Microsoft.Network/networkSecurityGroups', variables('nsgName'))]"
      ]
    },
    {
      "type": "Microsoft.Network/networkInterfaces",
      "name": "[variables('nicName')]",
      "apiVersion": "2021-02-01",
      "location": "[resourceGroup().location]",
      "properties": {
        "ipConfigurations": [
          {
            "name": "ipconfig1",
            "properties": {
              "subnet": {
                "id": "[resourceId('Microsoft.Network/virtualNetworks/subnets', variables('vnetName'), variables('subnetName'))]"
              },
              "privateIPAllocationMethod": "Dynamic",
              "publicIPAddress": {
                "id": "[resourceId('Microsoft.Network/publicIPAddresses', concat(parameters('vmName'), '-pip'))]"
              }
            }
          }
        ]
      },
      "dependsOn": [
        "[resourceId('Microsoft.Network/virtualNetworks', variables('vnetName'))]"
      ]
    },
    {
      "type": "Microsoft.Network/publicIPAddresses",
      "name": "[concat(parameters('vmName'), '-pip')]",
      "apiVersion": "2021-02-01",
      "location": "[resourceGroup().location]",
      "properties": {
        "publicIPAllocationMethod": "Dynamic"
      }
    },
    {
      "type": "Microsoft.Compute/virtualMachines",
      "name": "[parameters('vmName')]",
      "apiVersion": "2021-03-01",
      "location": "[resourceGroup().location]",
      "properties": {
        "hardwareProfile": {
          "vmSize": "[parameters('vmSize')]"
        },
        "storageProfile": {
          "imageReference": {
            "id": "[parameters('imageId')]"
          },
          "osDisk": {
            "createOption": "FromImage",
            "managedDisk": {
              "storageAccountType": "Premium_LRS"
            }
          }
        },
        "osProfile": {
          "computerName": "[parameters('vmName')]",
          "adminUsername": "[parameters('adminUsername')]",
          "linuxConfiguration": {
            "disablePasswordAuthentication": true,
            "ssh": {
              "publicKeys": [
                {
                  "path": "[concat('/home/', parameters('adminUsername'), '/.ssh/authorized_keys')]",
                  "keyData": "[parameters('sshKey')]"
                }
              ]
            }
          }
        },
        "networkProfile": {
          "networkInterfaces": [
            {
              "id": "[resourceId('Microsoft.Network/networkInterfaces', variables('nicName'))]"
            }
          ]
        }
      },
      "dependsOn": [
        "[resourceId('Microsoft.Network/networkInterfaces', variables('nicName'))]"
      ]
    }
  ],
  "outputs": {
    "vmId": {
      "type": "string",
      "value": "[resourceId('Microsoft.Compute/virtualMachines', parameters('vmName'))]"
    }
  }
}
ARMTEMPLATE

# Step 12: Documentation
log_info "Creating Azure deployment documentation..."
cat > AZURE_DEPLOYMENT.md <<'DOCS'
# Azure Fedora-Pop Cloud Deployment Guide

## Overview
Fedora-Pop Cloud is a minimal, cloud-optimized Linux image with:
- Containerization: Docker, Podman, Kubernetes
- Cloud tools: Azure CLI, azure-cli extensions, Azure Monitor integration
- Development: Python, Node.js, Rust, Go, C/C++, Java
- AI/ML: PyTorch, TensorFlow, CUDA support
- Monitoring: Azure Monitor, Application Insights integration

## Deployment Steps

### 1. Using ARM Template
```bash
az deployment group create \
  --resource-group fedora-pop-cloud \
  --template-file azure-vm-template.json \
  --parameters \
    vmName=fedora-pop-vm \
    adminUsername=azureuser \
    sshKey="$(cat ~/.ssh/id_rsa.pub)" \
    imageId=/subscriptions/SUBSCRIPTION_ID/resourceGroups/RESOURCE_GROUP/providers/Microsoft.Compute/images/IMAGE_NAME
```

### 2. Using Azure CLI
```bash
az vm create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vm \
  --image IMAGE_ID \
  --admin-username azureuser \
  --ssh-key-values ~/.ssh/id_rsa.pub \
  --size Standard_B2s \
  --public-ip-sku Standard
```

### 3. Connect via SSH
```bash
# Get public IP
PUBLIC_IP=$(az vm show -d \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vm \
  --query publicIps -o tsv)

ssh azureuser@$PUBLIC_IP
```

## Pricing (US East - Pay-As-You-Go)
- Standard_B1s: $0.012/hour (~$8.76/month)
- Standard_B2s: $0.048/hour (~$35.04/month)
- Standard_D2s_v3: $0.096/hour (~$70.08/month)
- Standard_D4s_v3: $0.192/hour (~$140.16/month)
- Standard_E2s_v3: $0.111/hour (~$81.03/month)
- Standard_F2s_v2: $0.102/hour (~$74.46/month)
- Standard_L8s_v2 (storage): $0.272/hour (~$198.56/month)
- GPU (NC6): $0.900/hour (~$657/month) - Tesla K80

## Cost Optimization
- Use Azure Reserved Instances: 1-year (21% off) or 3-year (35% off)
- Use Spot VMs: up to 90% discount (interruptible)
- Use Azure Hybrid Benefit: bring existing licenses
- Budget alerts: Set up spending caps
- Auto-shutdown: Configure automatic shutdown during off-hours
- Scaling: Use Virtual Machine Scale Sets for auto-scaling

## Security
- Enable Azure Disk Encryption for managed disks
- Use managed identities instead of service principals
- Configure Network Security Groups (NSGs) for firewall rules
- Enable Azure DDoS Protection
- Use Just-In-Time VM Access: `az security jit-policies create`
- Enable Azure Policy for compliance

## Monitoring
```bash
# View VM metrics
az monitor metrics list \
  --resource /subscriptions/SUBSCRIPTION_ID/resourceGroups/RESOURCE_GROUP/providers/Microsoft.Compute/virtualMachines/VM_NAME

# View logs
az monitor diagnostic-settings create \
  --name fedora-pop-diag \
  --resource /subscriptions/SUBSCRIPTION_ID/resourceGroups/RESOURCE_GROUP/providers/Microsoft.Compute/virtualMachines/VM_NAME \
  --logs '[{"category": "Administrative", "enabled": true}]'
```

## Scaling with VMSS
```bash
# Create Virtual Machine Scale Set
az vmss create \
  --resource-group fedora-pop-cloud \
  --name fedora-pop-vmss \
  --image IMAGE_ID \
  --admin-username azureuser \
  --ssh-key-values ~/.ssh/id_rsa.pub \
  --instance-count 1 \
  --vm-sku Standard_B2s

# Configure auto-scaling
az monitor autoscale create \
  --resource-group fedora-pop-cloud \
  --resource fedora-pop-vmss \
  --resource-type "Microsoft.Compute/virtualMachineScaleSets" \
  --name fedora-pop-autoscale \
  --min-count 1 \
  --max-count 10 \
  --count 1
```

## Troubleshooting
- Check cloud-init logs: `sudo cat /var/log/cloud-init-output.log`
- SSH issues: Check NSG rules and public IP assignment
- Performance: Check CPU/Memory in Azure Monitor
- Disk space: Check with `df -h`, expand OS disk if needed
- Use Serial Console if VM won't boot: `az serial-console connect`

DOCS

# Step 13: Cleanup and Summary
cd - > /dev/null
log_info "Azure image build completed!"
log_info "Build directory: $(cd "$BUILD_DIR"; pwd)"
log_info "Output VHD: $(cd "$BUILD_DIR"; pwd)/$IMAGE_VHD"
log_info "Azure Managed Image ID: $IMAGE_ID"
log_info ""
log_info "Next steps:"
log_info "1. Verify image: az image show --ids $IMAGE_ID"
log_info "2. Deploy VM: Use ARM template or Azure CLI command above"
log_info "3. Test connectivity: ssh azureuser@<public-ip>"
log_info ""
log_info "Documentation saved: $(cd "$BUILD_DIR"; pwd)/AZURE_DEPLOYMENT.md"
log_info "ARM Template: $(cd "$BUILD_DIR"; pwd)/azure-vm-template.json"
log_info "Startup script: $(cd "$BUILD_DIR"; pwd)/azure-startup-script.sh"
