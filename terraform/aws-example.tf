# Terraform Infrastructure as Code Examples
# Fedora-Pop Cloud Deployment

## AWS Deployment Example

```hcl
# AWS configuration
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "fedora-pop-cloud"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region for deployment"
}

variable "environment" {
  type        = string
  default     = "production"
  description = "Environment name"
}

variable "instance_type" {
  type        = string
  default     = "t3.medium"
  description = "EC2 instance type"
}

variable "instance_count" {
  type        = number
  default     = 1
  description = "Number of instances to launch"
}

# Data source for Fedora-Pop Cloud image
data "aws_ami" "fedora_pop_cloud" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["fedora-pop-cloud-*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# VPC and Networking
resource "aws_vpc" "fedora_pop" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "fedora-pop-vpc"
  }
}

resource "aws_subnet" "fedora_pop" {
  vpc_id                  = aws_vpc.fedora_pop.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "fedora-pop-subnet"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_internet_gateway" "fedora_pop" {
  vpc_id = aws_vpc.fedora_pop.id

  tags = {
    Name = "fedora-pop-igw"
  }
}

# Security Group
resource "aws_security_group" "fedora_pop" {
  name        = "fedora-pop-sg"
  description = "Security group for Fedora-Pop Cloud"
  vpc_id      = aws_vpc.fedora_pop.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "fedora-pop-sg"
  }
}

# EC2 Instances
resource "aws_instance" "fedora_pop" {
  count                   = var.instance_count
  ami                     = data.aws_ami.fedora_pop_cloud.id
  instance_type           = var.instance_type
  subnet_id               = aws_subnet.fedora_pop.id
  vpc_security_group_ids  = [aws_security_group.fedora_pop.id]
  associate_public_ip_address = true
  monitoring              = true

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 10
    delete_on_termination = true
    encrypted             = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = {
    Name = "fedora-pop-${count.index + 1}"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Launch Template (for Auto Scaling)
resource "aws_launch_template" "fedora_pop" {
  name_prefix   = "fedora-pop-"
  image_id      = data.aws_ami.fedora_pop_cloud.id
  instance_type = var.instance_type

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 10
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  monitoring {
    enabled = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "fedora_pop" {
  name                = "fedora-pop-asg"
  vpc_zone_identifier = [aws_subnet.fedora_pop.id]
  min_size            = 1
  max_size            = 10
  desired_capacity    = var.instance_count

  launch_template {
    id      = aws_launch_template.fedora_pop.id
    version = "$Latest"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Outputs
output "instance_public_ips" {
  value       = aws_instance.fedora_pop[*].public_ip
  description = "Public IP addresses of instances"
}

output "asg_name" {
  value       = aws_autoscaling_group.fedora_pop.name
  description = "Auto Scaling Group name"
}
```

## GCP Deployment Example

```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type        = string
  default     = "us-central1"
  description = "GCP region"
}

variable "zone" {
  type        = string
  default     = "us-central1-a"
  description = "GCP zone"
}

variable "machine_type" {
  type        = string
  default     = "n2-standard-2"
  description = "GCP machine type"
}

variable "instance_count" {
  type        = number
  default     = 1
  description = "Number of instances"
}

# Compute instances
resource "google_compute_instance" "fedora_pop" {
  count        = var.instance_count
  name         = "fedora-pop-${count.index + 1}"
  machine_type = var.machine_type
  zone         = var.zone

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
    startup-script = file("${path.module}/startup.sh")
  }

  tags = ["fedora-pop-cloud"]

  service_account {
    email  = google_service_account.fedora_pop.email
    scopes = ["cloud-platform"]
  }
}

# Service account
resource "google_service_account" "fedora_pop" {
  account_id   = "fedora-pop-sa"
  display_name = "Fedora Pop Service Account"
}

# Instance group manager (for scaling)
resource "google_compute_instance_group_manager" "fedora_pop" {
  name               = "fedora-pop-igm"
  base_instance_name = "fedora-pop"
  zone               = var.zone
  target_size        = var.instance_count

  version {
    instance_template = google_compute_instance_template.fedora_pop.id
  }
}

# Instance template
resource "google_compute_instance_template" "fedora_pop" {
  name_prefix   = "fedora-pop-"
  machine_type  = var.machine_type
  can_ip_forward = false

  disk {
    source_image = "projects/PROJECT_ID/global/images/fedora-pop-cloud"
    disk_size_gb = 10
    disk_type    = "pd-ssd"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    network = "default"
    access_config {}
  }

  metadata = {
    startup-script = file("${path.module}/startup.sh")
  }

  tags = ["fedora-pop-cloud"]

  service_account {
    email  = google_service_account.fedora_pop.email
    scopes = ["cloud-platform"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Outputs
output "instance_external_ips" {
  value       = google_compute_instance.fedora_pop[*].network_interface[0].access_config[0].nat_ip
  description = "External IP addresses"
}

output "igm_name" {
  value       = google_compute_instance_group_manager.fedora_pop.name
  description = "Instance Group Manager name"
}
```

## Azure Deployment Example

```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription ID"
}

variable "resource_group_name" {
  type        = string
  default     = "fedora-pop-cloud"
  description = "Resource group name"
}

variable "location" {
  type        = string
  default     = "East US"
  description = "Azure region"
}

variable "vm_size" {
  type        = string
  default     = "Standard_B2s"
  description = "VM size"
}

variable "instance_count" {
  type        = number
  default     = 1
  description = "Number of instances"
}

# Resource group
resource "azurerm_resource_group" "fedora_pop" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Project = "fedora-pop-cloud"
  }
}

# Network
resource "azurerm_virtual_network" "fedora_pop" {
  name                = "fedora-pop-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.fedora_pop.location
  resource_group_name = azurerm_resource_group.fedora_pop.name
}

resource "azurerm_subnet" "fedora_pop" {
  name                 = "fedora-pop-subnet"
  resource_group_name  = azurerm_resource_group.fedora_pop.name
  virtual_network_name = azurerm_virtual_network.fedora_pop.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Network Security Group
resource "azurerm_network_security_group" "fedora_pop" {
  name                = "fedora-pop-nsg"
  location            = azurerm_resource_group.fedora_pop.location
  resource_group_name = azurerm_resource_group.fedora_pop.name

  security_rule {
    name                       = "AllowSSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTP"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Network interface
resource "azurerm_network_interface" "fedora_pop" {
  count               = var.instance_count
  name                = "fedora-pop-nic-${count.index + 1}"
  location            = azurerm_resource_group.fedora_pop.location
  resource_group_name = azurerm_resource_group.fedora_pop.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.fedora_pop.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.fedora_pop[count.index].id
  }
}

resource "azurerm_network_interface_security_group_association" "fedora_pop" {
  count                     = var.instance_count
  network_interface_id      = azurerm_network_interface.fedora_pop[count.index].id
  network_security_group_id = azurerm_network_security_group.fedora_pop.id
}

# Public IP
resource "azurerm_public_ip" "fedora_pop" {
  count               = var.instance_count
  name                = "fedora-pop-pip-${count.index + 1}"
  location            = azurerm_resource_group.fedora_pop.location
  resource_group_name = azurerm_resource_group.fedora_pop.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Virtual machines
resource "azurerm_linux_virtual_machine" "fedora_pop" {
  count               = var.instance_count
  name                = "fedora-pop-vm-${count.index + 1}"
  location            = azurerm_resource_group.fedora_pop.location
  resource_group_name = azurerm_resource_group.fedora_pop.name
  size                = var.vm_size

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Compute/images/fedora-pop-cloud"

  admin_username = "azureuser"

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  network_interface_ids = [
    azurerm_network_interface.fedora_pop[count.index].id,
  ]

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Name = "fedora-pop-vm-${count.index + 1}"
  }
}

# Virtual Machine Scale Set (for scaling)
resource "azurerm_virtual_machine_scale_set" "fedora_pop" {
  name                = "fedora-pop-vmss"
  location            = azurerm_resource_group.fedora_pop.location
  resource_group_name = azurerm_resource_group.fedora_pop.name
  upgrade_policy_mode = "Automatic"

  sku {
    name     = var.vm_size
    tier     = "Standard"
    capacity = var.instance_count
  }

  storage_profile_image_reference {
    id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Compute/images/fedora-pop-cloud"
  }

  storage_profile_os_disk {
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Premium_LRS"
  }

  os_profile {
    computer_name_prefix = "fedora-pop-"
    admin_username       = "azureuser"
  }

  os_profile_linux_config {
    disable_password_authentication = true
    ssh_keys {
      path     = "/home/azureuser/.ssh/authorized_keys"
      key_data = file("~/.ssh/id_rsa.pub")
    }
  }

  network_profile {
    name    = "fedora-pop-nic-profile"
    primary = true

    ip_configuration {
      name      = "ipconfig1"
      primary   = true
      subnet_id = azurerm_subnet.fedora_pop.id
    }
  }

  tags = {
    Name = "fedora-pop-vmss"
  }
}

# Outputs
output "resource_group_name" {
  value       = azurerm_resource_group.fedora_pop.name
  description = "Resource group name"
}

output "public_ips" {
  value       = azurerm_public_ip.fedora_pop[*].ip_address
  description = "Public IP addresses"
}

output "vmss_name" {
  value       = azurerm_virtual_machine_scale_set.fedora_pop.name
  description = "VMSS name"
}
```

## Usage

```bash
# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Apply deployment
terraform apply

# Check outputs
terraform output

# Destroy resources
terraform destroy
```
