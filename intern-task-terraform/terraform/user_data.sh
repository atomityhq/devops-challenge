#!/bin/bash
set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y docker.io ufw

systemctl enable --now docker

# Create a non-root user with passwordless sudo.
if ! id deployer >/dev/null 2>&1; then
    useradd --create-home --shell /bin/bash deployer
fi

usermod -aG sudo,docker deployer
echo "deployer ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/deployer
chmod 0440 /etc/sudoers.d/deployer

# Reconstruct the application files.
mkdir -p /opt/intern-task-app/app

printf '%s' "${app_dockerfile_b64}" | base64 -d > /opt/intern-task-app/Dockerfile
printf '%s' "${app_source_b64}" | base64 -d > /opt/intern-task-app/app/app.py

# Build the application image.
docker build -t intern-task-app:local /opt/intern-task-app

# Configure the host firewall.
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow from "${ssh_cidr}" to any port 22 proto tcp
ufw allow "${app_port}/tcp"
ufw --force enable

# Create a systemd service for the application container.
cat > /etc/systemd/system/intern-task-app.service <<SERVICE
[Unit]
Description=Intern Task Application Container
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
Restart=always
RestartSec=5
ExecStartPre=-/usr/bin/docker rm -f intern-task-app
ExecStart=/usr/bin/docker run --name intern-task-app --network host -e PORT=${app_port} intern-task-app:local
ExecStop=/usr/bin/docker stop intern-task-app
ExecStopPost=-/usr/bin/docker rm -f intern-task-app

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now intern-task-app.service
