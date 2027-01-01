#!/bin/bash

set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

adduser --disabled-password --gecos "" app_user
usermod -aG sudo app_user

echo 'app_user ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/app_user

chmod 440 /etc/sudoers.d/app_user
visudo -cf /etc/sudoers.d/app_user

# Update and install necessary packages
apt-get update -y
# installing git, docker and ufw(host-level-firewall) in the Instance
apt-get install -y git docker.io ufw
systemctl enable --now docker

# cloning the git repository to the instance
cd /opt && git clone https://github.com/Sandeep929/devops-challenge.git

# building docker image
cd /opt/devops-challenge/intern-task-app/ && docker build -t my-app:v1 .

# configuring ufw
ufw default deny incoming
ufw default allow outgoing
ufw default deny routed

ufw allow 5000/tcp

ufw --force enable
ufw logging on

# Create systemd service
cat > /etc/systemd/system/intern-task-app.service <<'EOF'
[Unit]
Description=Intern Task Docker Application
After=docker.service ufw.service
Requires=docker.service ufw.service

[Service]
Type=simple
ExecStartPre=-/usr/bin/docker rm -f intern-task-app
ExecStart=/usr/bin/docker run --rm --name intern-task-app -p 5000:5000 my-app:v1
ExecStop=/usr/bin/docker stop intern-task-app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Validate systemd service
systemd-analyze verify /etc/systemd/system/intern-task-app.service

# Reload systemd configuration
systemctl daemon-reload

# Enable and start application service
systemctl enable --now intern-task-app.service