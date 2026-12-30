locals {
  source_dir = "/opt/${local.name}"

  # Everything the Dockerfile needs, taken from the app task's folder.
  source_files = setunion(
    ["Dockerfile", ".dockerignore", "requirements.txt"],
    fileset(local.app_dir, "app/**/*.py"),
  )

  cloud_config = {
    # Leaving out "default" means the AMI's stock ubuntu user is not created.
    users = [merge(
      {
        name        = var.admin_user
        shell       = "/bin/bash"
        lock_passwd = true
        sudo        = "ALL=(ALL) NOPASSWD:ALL"
      },
      var.ssh_public_key == null ? {} : { ssh_authorized_keys = [var.ssh_public_key] },
    )]
    disable_root = true
    ssh_pwauth   = false

    package_update = true
    packages       = ["docker.io", "docker-buildx", "ufw"]

    write_files = concat(
      [for f in local.source_files : {
        path     = "${local.source_dir}/${f}"
        encoding = "b64"
        content  = filebase64("${local.app_dir}/${f}")
      }],
      [{
        path = "/etc/systemd/system/${local.name}.service"
        content = templatefile("${path.module}/templates/app.service.tftpl", {
          name       = local.name
          image      = "${local.name}:local"
          source_dir = local.source_dir
          port       = local.app_port
        })
      }],
    )

    # Runs after the packages are installed. The firewall comes up first, and
    # "set -e" means the app is not started if that fails.
    runcmd = concat(
      [
        "set -e",
        "ufw default deny incoming",
        "ufw default allow outgoing",
        "ufw allow ${local.app_port}/tcp",
      ],
      var.ssh_public_key == null ? [] : ["ufw allow proto tcp from ${var.ssh_allowed_cidr} to any port 22"],
      [
        "ufw --force enable",
        "systemctl daemon-reload",
        "systemctl enable --now docker.service",
        "systemctl enable --now ${local.name}.service",
      ],
    )
  }
}

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = "#cloud-config\n${yamlencode(local.cloud_config)}"

  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 16 # GiB; the 8 GiB default is tight once Docker images are built
    encrypted   = true
  }

  tags = { Name = local.name }

  # cloud-init runs once per instance, so new user data cannot reach a running
  # one: acting on the change would only cause a replacement or a pointless
  # stop and start. To roll out new user data on purpose:
  #   terraform apply -replace=aws_instance.app
  lifecycle {
    ignore_changes = [user_data]
  }

  # First boot downloads packages, so the way out must exist by then.
  depends_on = [
    aws_route.internet,
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.web,
  ]
}
