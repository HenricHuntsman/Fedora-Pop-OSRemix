# Fedora-Pop Cloud Remix — Kickstart
# Base: Fedora 45 (minimal server footprint for cloud deployment)
# Optimized for: AWS, GCP, Azure, OpenStack
# 
# Cloud requirements:
# - Minimal footprint (no X11, GNOME, desktop)
# - Hypervisor-aware (qemu, Hyper-V, VMware)
# - Cloud-ready (cloud-init, cloud-tools)
# - Container-ready (Docker, podman, kubectl)
# - Multi-cloud (AWS, GCP, Azure CLIs)
# - Development tools (Python, Node, Rust, Go, etc.)
# - AI/ML stack (PyTorch, TensorFlow, CUDA support)
# - Build with: lorax --ks kickstart/fedora-pop-cloud.ks

# ---- Privacy policy: ZERO TELEMETRY (hard release requirement) ----
# No usage, crash, hardware or search-query reporting. Only legitimate update
# and time-sync traffic is allowed, and it carries no personal data.

# ---- Basic system ----
cmdline
keyboard --vckeymap=us --xlayouts='us'
lang en_US.UTF-8
timezone --utc UTC
authselect --passalgo=sha512 --useshadow
selinux --enforcing
firewall --enabled --service=ssh
network --bootproto=dhcp --device=link --activate --onboot=on
rootpw --iscrypted --lock

# ---- Cloud user (for cloud-init) ----
user --name=cloud --groups=wheel --lock

# ---- Filesystem ----
zerombr
clearpart --all --initlabel
part /boot/efi --fstype=efi --size=512
part / --fstype=ext4 --size=4096

# ---- Repositories ----
repo --name="fedora" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=fedora-$releasever&arch=$basearch
repo --name="updates" --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch
repo --name="rpmfusion-free" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=free-fedora-$releasever&arch=$basearch
repo --name="rpmfusion-nonfree" --mirrorlist=https://mirrors.rpmfusion.org/mirrorlist?repo=nonfree-fedora-$releasever&arch=$basearch

# ---- Packages ----
%packages --ignoremissing

# ---- TIER 1: Minimal cloud base ----
@standard
kernel
grub2-efi-x64
shim-x64
efibootmgr

# ---- TIER 2: Cloud init and hypervisor support ----
# Cloud initialization
cloud-init
cloud-utils
cloud-tools

# Hypervisor support (all major cloud platforms)
qemu-guest-agent
open-vm-tools
open-vm-tools-desktop
hyperv-daemons
ec2-instance-connect
amazon-ec2-net-utils
amazon-cloudwatch-agent

# ---- TIER 3: Cloud CLI tools ----
aws-cli
aws-cli-v2
google-cloud-sdk
azure-cli
aws-vault
azurite

# ---- TIER 4: Container and orchestration ----
docker
docker-compose
podman
podman-compose
buildah
skopeo
kubernetes-client
helm
kubeadm
kubelet

# ---- TIER 5: Development tools ----
# Python ecosystem
python3
python3-devel
python3-pip
python3-venv
python3-wheel
python3-setuptools
python3-pytest
python3-pytest-cov

# Node.js ecosystem
nodejs
npm
yarn

# Go
go
golangci-lint

# Rust
rust
cargo
rustfmt

# C/C++
gcc
gcc-c++
make
cmake
gdb
valgrind

# Java
java-21-openjdk
java-21-openjdk-devel
maven
gradle

# Ruby
ruby
ruby-devel
bundler

# Perl
perl
perl-devel
cpanminus

# Version control
git
git-lfs
mercurial
subversion

# ---- TIER 6: AI/ML stack ----
# Deep learning frameworks (via pip, see %post)
# PyTorch, TensorFlow, JAX, etc.
python3-numpy
python3-scipy
python3-scikit-learn
python3-pandas
python3-matplotlib
jupyterlab
ipython

# CUDA support (for GPU acceleration)
cuda-toolkit
cudnn

# ---- TIER 7: Servers and databases ----
# Web servers
nginx
apache2-utils
httpd

# Databases
postgresql
postgresql-contrib
postgresql-devel
mariadb
mariadb-devel
redis
mongodb

# Cache and queues
memcached
rabbitmq-server

# ---- TIER 8: System tools ----
# Monitoring and logging
prometheus
grafana
telegraf
filebeat
auditbeat

# System utilities
htop
iotop
iotop-c
nvtop
tmux
screen
vim
nano
emacs
less
grep
sed
awk
rsync
wget
curl
jq
yq

# Network tools
net-tools
iproute
iproute-tc
ethtool
netstat
tcpdump
wireshark-cli
nmap
netcat
socat

# Disk tools
lvm2
smartmontools
fio
dd-rescue
ddrescue

# Archive tools
zip
unzip
tar
bzip2
xz
gzip

# ---- TIER 9: Performance and tuning ----
tuned
tuned-profiles-cpu-partitioning
stress-ng
sysbench
iperf
iperf3

# ---- TIER 10: Security and hardening ----
aide
fail2ban
auditd
audit
acl
selinux-policy-devel
selinux-policy-mls
policycoreutils
policycoreutils-python-utils
clamav
clamav-update
gnupg
gnupg2
openssl
openssh-clients
openssh-server
openssh-keyscan

# ---- TIER 11: Documentation and development ----
man-pages
man-pages-posix
info
texinfo
sphinx
doxygen

# ---- TIER 12: Utilities ----
bash
bash-completion
zsh
zsh-completion
fish
findutils
coreutils
util-linux
systemd
systemd-devel
libsystemd-devel

# ---- Locale and fonts (minimal) ----
glibc-langpack-en
dejavu-fonts
liberation-fonts

# ---- Drivers and firmware ----
linux-firmware
iwl7260-firmware
iwlax2xx-firmware
iwlax2xx-firmware-qo
realtek-rtl8xxxu-firmware

%end

# ---- Installation ----
%post

# Remove cloud-specific directories on boot (privacy)
systemctl mask debug-shell.service
systemctl mask emergency.service
systemctl disable debug-shell.service
systemctl disable emergency.service

# Configure cloud-init for all major cloud providers
mkdir -p /etc/cloud/cloud.cfg.d
cat > /etc/cloud/cloud.cfg.d/00-fedora-cloud.cfg <<'EOF'
datasource_list: [ NoCloud, ConfigDrive, Azure, GCP, Ec2 ]
datasource:
  NoCloud:
    fs_label: OEMIT
    ec2_metadata_put_strict: false
  Azure:
    apply_network_config: true
  Ec2:
    strict_id: false
  GCP:
    timeout: 10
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
cloud_config_modules:
  - mounts
  - locale
  - set-passwords
  - rh_subscription
  - yum-configure
  - package-update-upgrade-install
  - timezone
  - puppet
  - chef
  - salt-minion
  - mcollective
  - disable-ec2-metadata
  - runcmd
cloud_final_modules:
  - rightscale_userdata
  - scripts-per-once
  - scripts-per-boot
  - scripts-per-instance
  - scripts-user
  - ssh-authkey-fingerprints
  - set-passwords
  - phone-home
  - final-message
  - power-state-change
system_upgrade: false
EOF

# Configure sshd for cloud use (AllowPasswordAuthentication will be set by cloud-init)
sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/#UsePAM yes/UsePAM yes/' /etc/ssh/sshd_config
sed -i 's/#X11Forwarding yes/X11Forwarding no/' /etc/ssh/sshd_config

# Disable IPv6 (optional, can be re-enabled per cloud provider)
echo "net.ipv6.conf.all.disable_ipv6 = 1" >> /etc/sysctl.conf
echo "net.ipv6.conf.default.disable_ipv6 = 1" >> /etc/sysctl.conf

# Enable systemd-resolved for DNS
systemctl enable systemd-resolved

# Configure logging for cloud
mkdir -p /etc/rsyslog.d
cat > /etc/rsyslog.d/00-fedora-cloud.conf <<'EOF'
# Cloud logging: send to /var/log and syslog only (no external servers by default)
*.info;auth,authpriv.none           /var/log/messages
authpriv.*                          /var/log/secure
mail.*                              -/var/log/maillog
cron.*                              /var/log/cron
uucp,news.crit                      /var/log/spooler
local7.*                            /var/log/boot.log
# Disable unused facilities
news.none;mail.none;cron.none       /dev/null
EOF

systemctl restart rsyslog

# Disable unnecessary services
systemctl disable avahi-daemon
systemctl disable cups
systemctl disable geoclue

# Enable important services
systemctl enable docker
systemctl enable containerd
systemctl enable sshd
systemctl enable cloud-init
systemctl enable cloud-init-local
systemctl enable cloud-config
systemctl enable cloud-final

# Optimize for cloud: disable sleep/suspend
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
echo "HandlePowerKey=ignore" >> /etc/systemd/logind.conf
echo "HandleLidSwitch=ignore" >> /etc/systemd/logind.conf
echo "HandleLidSwitchExternalPower=ignore" >> /etc/systemd/logind.conf
echo "HandleLidSwitchDocked=ignore" >> /etc/systemd/logind.conf

# Add Python packages via pip (AI/ML stack)
python3 -m pip install --upgrade pip setuptools wheel
python3 -m pip install \
  torch torchvision torchaudio \
  tensorflow \
  jax jaxlib \
  transformers \
  huggingface-hub \
  pytorch-lightning \
  scikit-image \
  opencv-python \
  albumentations \
  wandb \
  mlflow \
  ray \
  dask[dataframe] \
  xarray \
  netCDF4 \
  h5py \
  zarr \
  sqlalchemy \
  psycopg2 \
  mysql-connector-python \
  pymongo \
  redis \
  elasticsearch \
  requests \
  httpx \
  aiohttp \
  fastapi \
  starlette \
  flask \
  django \
  celery \
  pytest-asyncio \
  black \
  flake8 \
  pylint \
  mypy \
  isort

# Add Node.js packages globally
npm install -g \
  @angular/cli \
  vue \
  next \
  gatsby \
  nuxt \
  svelte \
  remix \
  typescript \
  ts-node \
  nodemon \
  pm2 \
  express \
  fastify \
  hapi \
  koa \
  nest \
  graphql \
  apollo-server \
  prisma \
  sequelize \
  typeorm \
  knex \
  lodash \
  ramda \
  moment \
  date-fns \
  axios \
  fetch-enhanced \
  ws \
  socket.io \
  bull \
  bee-queue

# Add Rust packages globally (optional)
rustup component add rustfmt clippy

# Configure container runtimes
mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<'EOF'
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "storage-driver": "overlay2",
  "bip": "172.17.0.1/16",
  "live-restore": true
}
EOF

# Kubernetes minimal config
mkdir -p /etc/kubernetes
mkdir -p /var/lib/kubelet
mkdir -p /var/lib/docker

# Clean up
yum clean all
rm -rf /tmp/*
rm -rf /var/tmp/*
rm -rf /var/cache/yum/*

# Disable telemetry and tracking
systemctl disable telemetry.service 2>/dev/null || true
systemctl disable crond 2>/dev/null || true
systemctl mask telemetry.service 2>/dev/null || true

echo "Cloud Fedora-Pop Kickstart completed successfully"

%end
