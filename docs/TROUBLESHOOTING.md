# 🛠️ Fedora-Pop Remix: Troubleshooting Guide

## 🎮 Gaming Issues

### "Game won't start" or "Black screen"
```bash
# Check Proton installation
proton-call --version

# Try different Proton version
# In Steam: Right-click game → Properties → Compatibility → Select different Proton

# Enable debug logs
export PROTON_LOG=1
export PROTON_LOG_DIR=/tmp/proton_logs

# Check logs
cat /tmp/proton_logs/proton-*.log
```

### "No controller detected"
```bash
# List input devices
evtest

# Check SDL2 input
export SDL_JOYSTICK_DEBUG=1

# Install controller tools
sudo dnf install evtest xpadneo-dkms
```

### "Low GPU performance in games"
```bash
# Check GPU usage
nvidia-smi

# Ensure no power limits
nvidia-smi -pm 1  # Enable persistence mode

# Check if game is using GPU
lsof | grep -i nvidia

# Monitor with mangohud
export MANGOHUD=1
```

### "Game crashes on startup"
```bash
# Try compatibility mode
protondb-query <game_name>

# Install Windows DLLs
winetricks -q d3dx9 d3d11 vcrun2019

# Clear shader cache
rm -rf ~/.cache/fteqw
rm -rf ~/.cache/ProtonPrefixes

# Try different DXVK version
export DXVK_HUD=memory
```

---

## 🤖 AI/ML Issues

### "PyTorch not using GPU"
```bash
# Check CUDA availability
python3 << 'EOF'
import torch
print(f"CUDA available: {torch.cuda.is_available()}")
print(f"CUDA device: {torch.cuda.get_device_name(0)}")
print(f"PyTorch version: {torch.__version__}")
EOF

# Reinstall with CUDA support
pip uninstall torch
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
```

### "TensorFlow not detecting GPU"
```bash
# Check GPU detection
python3 << 'EOF'
import tensorflow as tf
print(f"GPUs: {tf.config.list_physical_devices('GPU')}")
print(f"Built with CUDA: {tf.test.is_built_with_cuda()}")
EOF

# Reinstall TensorFlow with CUDA
pip uninstall tensorflow
pip install tensorflow[and-cuda]
```

### "Jupyter notebook won't start"
```bash
# Check installation
jupyter --version

# Start with verbose output
jupyter notebook --debug

# Access from browser
http://localhost:8888

# If kernel dies, reinstall
python3 -m pip install --upgrade ipykernel
python3 -m ipykernel install --user
```

### "CUDA out of memory"
```bash
# Check available VRAM
nvidia-smi

# In Python, reduce batch size or model size
# Or use gradient checkpointing
import torch
torch.cuda.empty_cache()

# Monitor GPU memory
watch -n 1 nvidia-smi
```

### "NVIDIA drivers not loading"
```bash
# Check installation
nvidia-smi

# If not found, install drivers
sudo dnf install akmod-nvidia nvidia-driver

# Wait for akmods to compile
systemctl enable akmods
sudo systemctl restart akmods

# Check dmesg for errors
sudo dmesg | grep -i nvidia

# Reboot if needed
sudo reboot
```

---

## 👨‍💻 Development Issues

### "Python virtual environment not working"
```bash
# Create fresh venv
python3 -m venv myenv
source myenv/bin/activate

# Install packages
pip install -r requirements.txt

# Deactivate
deactivate
```

### "npm packages not installing"
```bash
# Clear cache
npm cache clean --force

# Update npm
npm install -g npm@latest

# Install from scratch
rm -rf node_modules package-lock.json
npm install
```

### "Docker daemon not starting"
```bash
# Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# Check status
sudo systemctl status docker

# If still failing, check logs
sudo journalctl -u docker -n 50
```

### "Podman permission denied"
```bash
# Fix ownership
sudo chown $USER:$USER ~/.local/share/containers

# Or use with sudo
sudo podman run -it ubuntu bash
```

### "Git clone timing out"
```bash
# Increase timeout
git config --global http.postBuffer 157286400

# Or use SSH instead
git clone git@github.com:user/repo.git

# Check network
ping github.com
```

### "IDE won't open (VS Code, etc)"
```bash
# Try from terminal
code .

# Or flatpak version
flatpak run com.visualstudio.code

# Check for port conflicts
sudo lsof -i :8000
```

---

## ⚡ Performance Issues

### "System very slow on boot"
```bash
# Check boot time
systemd-analyze
systemd-analyze blame

# Services taking long
systemd-analyze critical-chain

# Disable slow services
sudo systemctl disable service_name
sudo systemctl mask service_name
```

### "High RAM usage"
```bash
# Check what's using RAM
free -h
top
htop

# Check for memory leaks
ps aux --sort=-%mem | head

# Clear caches
sudo sysctl -w vm.drop_caches=3
```

### "High disk usage"
```bash
# Check disk space
df -h

# Find large files
du -sh /* | sort -hr

# Clean package cache
sudo dnf clean all

# Remove unused packages
sudo dnf autoremove
```

### "CPU running hot"
```bash
# Check temperatures
sensors

# Monitor CPU usage
htop
top

# Check runaway processes
ps aux --sort=-%cpu | head

# Reduce turbo boost if needed
echo 1 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo
```

### "Network very slow"
```bash
# Check speed
speedtest-cli

# Check latency
ping 8.8.8.8

# Check WiFi quality
iwconfig

# Check DNS
nslookup google.com

# Change DNS
sudo nano /etc/resolv.conf
# Add: nameserver 8.8.8.8
```

---

## 🔒 Security Issues

### "SELinux blocking applications"
```bash
# Check violations
sudo semanage audit2allow -a

# Temporarily disable SELinux
sudo setenforce 0

# Or set to permissive mode
sudo sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
sudo setenforce 1

# Check status
getenforce
```

### "Firewall blocking services"
```bash
# List all zones
sudo firewall-cmd --get-active-zones

# Add service to firewall
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload

# Allow specific port
sudo firewall-cmd --permanent --add-port=3000/tcp
sudo firewall-cmd --reload
```

### "SSH key issues"
```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your@email.com"

# Fix permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub

# Add to ssh-agent
ssh-add ~/.ssh/id_ed25519

# Test SSH
ssh -v git@github.com
```

### "Can't connect to VPN"
```bash
# Check OpenVPN
sudo systemctl status openvpn

# Start OpenVPN
sudo systemctl enable openvpn
sudo systemctl start openvpn

# Check connection
ip route | grep vpn

# Debug with verbose output
sudo openvpn --config config.ovpn --verb 9
```

---

## 🖥️ Hardware Issues

### "NVIDIA GPU not detected"
```bash
# Check if hardware present
lspci | grep -i nvidia

# Install drivers
sudo dnf install akmod-nvidia

# Wait for akmods
sudo akmods
sudo dracut -f

# Check installation
nvidia-smi

# If still not working
sudo dmesg | grep -i nvidia
```

### "WiFi not connecting"
```bash
# List network interfaces
nmcli device

# Scan for networks
sudo nmcli device wifi list

# Connect to network
nmcli device wifi connect SSID --ask

# Check status
nmcli device status
```

### "Bluetooth not working"
```bash
# Check Bluetooth service
sudo systemctl status bluetooth

# Enable if disabled
sudo systemctl enable bluetooth
sudo systemctl start bluetooth

# Check devices
bluetoothctl
# In bluetoothctl: scan on, connect <MAC>
```

### "Audio not working"
```bash
# Check audio devices
aplay -l
pactl list short sinks

# Check PulseAudio
pulseaudio --start

# Alsamixer for volume
alsamixer

# Check if muted
amixer sget Master
```

---

## 📦 Package Issues

### "dnf is very slow"
```bash
# Clear cache
sudo dnf clean all

# Check repository status
dnf repolist

# Disable slow repositories
sudo dnf config-manager --set-disabled slow_repo

# Update metadata
sudo dnf makecache
```

### "Package conflicts"
```bash
# Check conflicts
dnf install package

# Try different version
dnf install package-version

# Or use --skip-broken
sudo dnf install --skip-broken package
```

### "Dependency issues"
```bash
# Install missing dependencies
sudo dnf install -y $(sudo dnf deplist package | grep dependency | awk '{print $2}' | sort -u)

# Or use dnf to auto-resolve
sudo dnf install package --assumeyes
```

---

## 🔧 System Recovery

### "System won't boot"
```bash
# Boot into emergency mode
# At GRUB: press E, add "systemd.unit=emergency.target" to kernel line
# Press Ctrl+X

# In emergency shell:
journalctl -xe
mount -o remount,rw /

# Fix and reboot
reboot
```

### "Corrupted grub"
```bash
# Boot from live USB
# Then:
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
sudo grub2-install /dev/sda

# Or on UEFI:
sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg
```

### "Corrupted filesystem"
```bash
# Check filesystem
sudo fsck /dev/sda1

# If needed, force check on next boot
sudo touch /forcefsck
reboot
```

---

## 📊 Diagnostic Tools

### Full system check
```bash
bash scripts/security-check.sh
bash scripts/benchmark-system.sh
bash tests/comprehensive-test.sh build/Fedora-Pop-*.iso
```

### System information
```bash
# CPU info
lscpu

# Memory info
free -h

# GPU info
lspci | grep -i vga

# Disk info
lsblk

# Network info
ip addr
nmcli device
```

### Real-time monitoring
```bash
# System monitor
htop

# Better system monitor
btop

# Disk I/O
iotop

# Network
nethogs

# GPU monitoring
nvidia-smi dmon

# Combined monitor
watch -n 1 'echo "=== CPU ==="; top -bn1 | head -5; echo "=== DISK ==="; df -h /; echo "=== GPU ==="; nvidia-smi'
```

---

## 🎯 Getting Help

### Before reporting issues:
1. Run all diagnostics:
   ```bash
   bash scripts/benchmark-system.sh
   bash scripts/security-check.sh
   sudo journalctl -xe > /tmp/logs.txt
   ```

2. Collect system info:
   ```bash
   lscpu > /tmp/sysinfo.txt
   free -h >> /tmp/sysinfo.txt
   lspci >> /tmp/sysinfo.txt
   ```

3. Report with:
   - System specs (CPU, RAM, GPU)
   - Exact error message
   - Steps to reproduce
   - Diagnostic output
   - ISO version

### Resources:
- Fedora Wiki: https://fedoraproject.org/wiki/
- NVIDIA: https://docs.nvidia.com/datacenter/
- PyTorch: https://pytorch.org/docs/
- TensorFlow: https://www.tensorflow.org/guide/
- Steam/Proton: https://protondb.com/

---

**Still stuck? Open an issue on GitHub!** 🚀
HenricHuntsman/Fedora-Pop-OSRemix/issues
