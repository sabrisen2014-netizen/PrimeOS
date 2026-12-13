#!/bin/bash
set -e

mkdir -p primeos-build
cd primeos-build

# Debian 12 (Bookworm) sunucu adresleri ve ayarlari ile yapilandir
lb config \
  --mode debian \
  --distribution bookworm \
  --mirror-bootstrap "http://debian.org" \
  --mirror-chroot "http://debian.org" \
  --mirror-chroot-security "http://debian.org" \
  --mirror-binary "http://debian.org" \
  --mirror-binary-security "http://debian.org" \
  --archive-areas "main contrib non-free non-free-firmware" \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --bootappend-live "boot=live components quiet splash" \
  --iso-application "PrimeOS" \
  --iso-volume "PRIMEOS_LIVE" \
  --memtest none

# 1 GB RAM + Minecraft + Oyun/Multimedya paket listesi
mkdir -p config/package-lists
cat << 'EOF' > config/package-lists/primeos.list.chroot
xfce4
xfce4-terminal
xfce4-taskmanager
lightdm
lightdm-gtk-greeter
zram-tools
gamemode
mesa-utils
libgl1-mesa-dri
vulkan-tools
openjdk-17-jre
mpv
falkon
abiword
gnumeric
file-roller
network-manager-gnome
pulseaudio
pavucontrol
plymouth
plymouth-themes
calamares
calamares-settings-debian
wget
curl
EOF

# PrimeOS marka kimligi ve acilis ayarlari
mkdir -p config/includes.chroot/etc
echo "PrimeOS" > config/includes.chroot/etc/hostname

cat << 'EOF' > config/includes.chroot/etc/os-release
PRETTY_NAME="PrimeOS 1.0 Lite"
NAME="PrimeOS"
VERSION_ID="1.0"
VERSION="1.0 (Lite)"
ID=primeos
ID_LIKE=debian
HOME_URL="https://github.com"
EOF

# 1 GB RAM icin ZRAM sikistirma ayari (%75 bellek sikistirma)
mkdir -p config/includes.chroot/etc/default
cat << 'EOF' > config/includes.chroot/etc/default/zramswap
ALGO=zstd
PERCENT=75
PRIORITY=100
EOF

# Java icin 1 GB RAM optimizasyonu
mkdir -p config/includes.chroot/etc/profile.d
cat << 'EOF' > config/includes.chroot/etc/profile.d/primeos-java.sh
export _JAVA_OPTIONS="-Xmx650M -Xms256M -XX:+UseG1GC"
EOF

# ISO dosyasini derle
sudo lb build

# Ciktiyi isimlendir
mv live-image-amd64.hybrid.iso ../PrimeOS-1.0-amd64.iso
