#!/bin/bash

# Exit on error and trace commands for debugging
set -x

echo "=== Starting installation on x86_64 architecture ==="

# Verify system architecture
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
    echo "错误: 此脚本专为 x86_64 架构设计。检测到的架构是 $ARCH。"
    exit 1
fi
echo "系统架构确认: $ARCH"

# Update system and install dependencies
echo "更新系统包列表并安装依赖..."
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get install -y curl wget apt-transport-https ca-certificates gnupg lsb-release

# Install Docker
echo "安装 Docker..."
sudo apt-get install -y docker.io
sudo systemctl enable docker
sudo systemctl start docker

# Add current user to docker group
echo "将当前用户添加到 docker 组..."
sudo usermod -aG docker $USER && newgrp docker
# 注意：要使组权限更改生效，您需要注销后重新登录，或执行 'newgrp docker'[7](@ref)
echo "请注意：Docker 组权限更改需要重新登录终端或执行 'newgrp docker' 后才能生效。"

# Install kubectl for x86_64
echo "为 x86_64 架构安装 kubectl..."
curl -LO "https://storage.googleapis.com/kubernetes-release/release/$(curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/

# Install Minikube for x86_64
echo "为 x86_64 架构安装 Minikube..."
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Start Minikube with Docker driver and Calico CNI
echo "启动 Minikube 使用 Docker 驱动和 Calico CNI..."
sudo -b minikube start --driver=docker --cni=calico --force

# Enable Minikube addons
echo "启用 Minikube 插件..."
sudo minikube addons enable metrics-server
sudo minikube addons enable dashboard

# Wait for Minikube to be ready
echo "等待 Minikube 集群就绪约60秒..."
sleep 60

# Display installation status
echo "=== 安装完成 ==="
minikube version
kubectl version --client
docker --version

echo "=== Minikube 状态 ==="
sudo minikube status

echo "=== Kubernetes 集群信息 ==="
sudo kubectl cluster-info

echo "=== 节点状态 ==="
sudo kubectl get nodes

# Create alias for easy kubectl usage
echo "配置命令行别名..."
cat <<EOF >> /home/ubuntu/.bashrc
alias k='kubectl'
alias do='--dry-run=client -o yaml'
alias now='--force --grace-period 0'
EOF

# Source the bashrc to apply changes
source /home/ubuntu/.bashrc

echo "Minikube 安装已成功完成！"
echo "后续操作提示:"
echo "1. 要使 Docker 组权限生效，请注销后重新登录，或在此终端执行 'newgrp docker'。"
echo "2. 访问 Minikube 仪表板: sudo minikube dashboard"
echo "3. 检查集群状态: sudo minikube status"