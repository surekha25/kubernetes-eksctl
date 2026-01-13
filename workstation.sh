#!/bin/bash
set -e

# Disk resize (safe)
growpart /dev/nvme0n1 4 || true
lvextend -L +30G /dev/mapper/RootVG-varVol || true
xfs_growfs /var || true

# Docker install
dnf -y install dnf-plugins-core
dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl start docker
systemctl enable docker
usermod -aG docker ec2-user

# kubectl (official source)
curl -LO https://dl.k8s.io/release/v1.34.2/bin/linux/amd64/kubectl
chmod +x kubectl
mv kubectl /usr/local/bin/

# eksctl install
ARCH=amd64
PLATFORM=$(uname -s)_$ARCH
curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$PLATFORM.tar.gz"
tar -xzf eksctl_$PLATFORM.tar.gz -C /tmp
mv /tmp/eksctl /usr/local/bin/
rm eksctl_$PLATFORM.tar.gz