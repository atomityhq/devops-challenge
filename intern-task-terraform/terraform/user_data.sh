
#!/bin/bash
set -euxo pipefail

# Save bootstrap output for troubleshooting
exec > >(tee -a /var/log/user-data.log) 2>&1

# 1. Install required packages
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  docker.io \
  git \
  ufw

# 2. Create a non-root administrator
if ! id internadmin >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash internadmin
fi

echo "internadmin ALL=(ALL) NOPASSWD:ALL" \
  > /etc/sudoers.d/internadmin

chmod 0440 /etc/sudoers.d/internadmin

visudo -cf /etc/sudoers.d/internadmin

# 3. Start Docker automatically
systemctl enable --now docker

# 4. Configure the host firewall
ufw default deny incoming
ufw default allow outgoing
ufw allow 5000/tcp
ufw --force enable

# 5. Retrieve the actual application source
REPO_URL="https://github.com/konigdave/devops-challenge.git"
APP_BRANCH="feature/intern-task-app"
APP_DIRECTORY="/opt/devops-challenge"

git clone \
  --depth 1 \
  --single-branch \
  --branch "${APP_BRANCH}" \
  "${REPO_URL}" \
  "${APP_DIRECTORY}"

# 6. Build the actual application image
docker build \
  --tag intern-task-app:local \
  "${APP_DIRECTORY}/intern-task-app"

# 7. Create a systemd service for the container
cat > /etc/systemd/system/intern-task-app.service <<'EOF'
[Unit]
Description=Intern Task Application Container
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
Restart=always
RestartSec=5
ExecStartPre=-/usr/bin/docker rm -f intern-task-app
ExecStart=/usr/bin/docker run --rm --name intern-task-app --network host intern-task-app:local
ExecStop=/usr/bin/docker stop intern-task-app

[Install]
WantedBy=multi-user.target
EOF

# 8. Enable and start the application
systemctl daemon-reload
systemctl enable --now intern-task-app.service
