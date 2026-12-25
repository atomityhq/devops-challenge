resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "intern-task-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "intern-task-public-subnet"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "intern-task-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "intern-task-public-route-table"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name        = "intern-task-sg"
  description = "Allow SSH and application traffic"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  ingress {
    description = "Application access"
    from_port   = 5000
    to_port     = 5000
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
    Name = "intern-task-sg"
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  # Do not replace the instance when user_data changes.
  user_data_replace_on_change = false

  user_data = <<-EOF
    #!/bin/bash
    set -eux

    # Create a non-root user with passwordless sudo.
    useradd --create-home --shell /bin/bash appuser

    echo "appuser ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/appuser
    chmod 0440 /etc/sudoers.d/appuser

    # Install required packages.
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
      docker.io \
      git \
      ufw \
      iptables \
      sudo

    # Configure the host firewall.
    ufw --force reset
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow from ${var.ssh_allowed_cidr} to any port 22 proto tcp
    ufw --force enable

    # Start Docker.
    systemctl enable docker
    systemctl start docker

    # Download the repository and build the real application.
    git clone --depth 1 --branch main \
      https://github.com/WiliamAlbano/devops-challenge.git \
      /opt/intern-task-app

    cd /opt/intern-task-app/intern-task-app

    docker build -t intern-task-app:latest .

    # Configure Docker's forwarding firewall.
    cat > /usr/local/sbin/intern-task-firewall.sh <<'SCRIPT'
    #!/bin/bash
    set -e

    EXT_IF=$(ip -o -4 route show to default | awk '{print $5; exit}')

    if [ -z "$EXT_IF" ]; then
      echo "Could not determine external network interface"
      exit 1
    fi

    iptables -N DOCKER-USER 2>/dev/null || true
    iptables -F DOCKER-USER

    # Allow responses to established connections.
    iptables -A DOCKER-USER \
      -m conntrack --ctstate ESTABLISHED,RELATED -j RETURN

    # Allow external access to the application port only.
    iptables -A DOCKER-USER \
      -i "$EXT_IF" -p tcp --dport 5000 -j RETURN

    # Block other externally forwarded traffic.
    iptables -A DOCKER-USER -i "$EXT_IF" -j DROP

    # Preserve other internal forwarding rules.
    iptables -A DOCKER-USER -j RETURN
    SCRIPT

    chmod 0755 /usr/local/sbin/intern-task-firewall.sh

    # Make firewall rules persistent across reboots.
    cat > /etc/systemd/system/intern-task-firewall.service <<'UNIT'
    [Unit]
    Description=Intern Task Docker Firewall
    Requires=docker.service
    After=docker.service

    [Service]
    Type=oneshot
    RemainAfterExit=yes
    ExecStart=/usr/local/sbin/intern-task-firewall.sh

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable --now intern-task-firewall.service

    # Manage the application container through systemd.
    cat > /etc/systemd/system/intern-task-app.service <<'UNIT'
    [Unit]
    Description=Intern Task Application
    Requires=docker.service intern-task-firewall.service
    After=docker.service intern-task-firewall.service

    [Service]
    Restart=always
    RestartSec=5
    ExecStartPre=-/usr/bin/docker rm -f intern-task-app
    ExecStart=/usr/bin/docker run --name intern-task-app -p 5000:5000 intern-task-app:latest
    ExecStop=/usr/bin/docker stop intern-task-app

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable --now intern-task-app.service
  EOF

  tags = {
    Name = "intern-task-app"
  }
}