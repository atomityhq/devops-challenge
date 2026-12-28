locals {
  # Keep this aligned with intern-task-app/Dockerfile (ENV PORT=8080).
  app_port = 8080
}

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "intern-task-app-vpc"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "intern-task-app-igw"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "intern-task-app-public-subnet"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "intern-task-app-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name        = "intern-task-app-sg"
  description = "SSH from the configured CIDR and public HTTP access to the app only."
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from the operator's trusted CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    description = "HTTP access to the application"
    from_port   = local.app_port
    to_port     = local.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound access is needed for package repositories and the Docker base image.
  egress {
    description = "Outbound package and image downloads"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "intern-task-app-sg"
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  # Bootstrap the same app and Dockerfile as the Kubernetes task. The source is
  # embedded so cloud-init does not depend on a second repository or a branch URL.
  user_data = <<-USERDATA
    #!/bin/bash
    set -euxo pipefail

    dnf update -y
    dnf install -y docker firewalld

    id -u devops >/dev/null 2>&1 || useradd --create-home --shell /bin/bash devops
    printf '%s\n' 'devops ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/devops
    chmod 0440 /etc/sudoers.d/devops

    # Configure the host firewall with a default-drop policy. SSH is allowed
    # only from ssh_cidr; the application listens on and exposes TCP 8080.
    systemctl enable --now firewalld
    firewall-cmd --set-default-zone=drop
    firewall-cmd --permanent --set-default-zone=drop
    PRIMARY_INTERFACE=$(ip -o route show default | awk '{print $5; exit}')
    test -n "$PRIMARY_INTERFACE"
    firewall-cmd --permanent --zone=drop --change-interface="$PRIMARY_INTERFACE"
    firewall-cmd --permanent --zone=drop --add-port=${local.app_port}/tcp
    firewall-cmd --permanent --zone=drop --add-rich-rule='rule family="ipv4" source address="${var.ssh_cidr}" port port="22" protocol="tcp" accept'
    firewall-cmd --reload

    systemctl enable --now docker

    install -d -m 0755 /opt/intern-task-app/app
    cat > /opt/intern-task-app/app/app.py <<'PY'
    import http.server
    import os

    PORT = int(os.environ.get("PORT", "5000"))


    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path == "/healthz":
                body = b"ok\n"
            else:
                body = b"hello from intern-task\n"
            self.send_response(200)
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, fmt, *args):
            pass


    if __name__ == "__main__":
        print(f"listening on 0.0.0.0:{PORT}", flush=True)
        http.server.HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
    PY

    cat > /opt/intern-task-app/Dockerfile <<'DOCKERFILE'
    FROM python:3.12-slim

    ENV PYTHONDONTWRITEBYTECODE=1 \
        PYTHONUNBUFFERED=1 \
        PORT=8080

    WORKDIR /app

    RUN groupadd --system --gid 10001 app \
        && useradd --system --uid 10001 --gid app \
           --home-dir /app --no-create-home --shell /usr/sbin/nologin app

    COPY app/ ./app/

    USER 10001:10001

    EXPOSE 8080

    CMD ["python", "-u", "app/app.py"]
    DOCKERFILE

    docker build --pull -t intern-task-app:local /opt/intern-task-app

    cat > /etc/systemd/system/intern-task-app.service <<'UNIT'
    [Unit]
    Description=Intern task application container
    Requires=docker.service
    After=docker.service network-online.target
    Wants=network-online.target

    [Service]
    Type=simple
    Restart=always
    RestartSec=5
    TimeoutStartSec=0
    ExecStartPre=-/usr/bin/docker rm -f intern-task-app
    ExecStart=/usr/bin/docker run --rm --name intern-task-app --publish 0.0.0.0:${local.app_port}:${local.app_port} --env PORT=${local.app_port} intern-task-app:local
    ExecStop=-/usr/bin/docker stop --time 10 intern-task-app

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable --now intern-task-app.service
  USERDATA

  depends_on = [aws_route_table_association.public]

  # cloud-init runs at first boot. Ignore future user_data edits so an unrelated
  # change cannot force instance replacement or imply that cloud-init reruns.
  lifecycle {
    ignore_changes = [user_data]
  }

  tags = {
    Name = "intern-task-app"
  }
}
