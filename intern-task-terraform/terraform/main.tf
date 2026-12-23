locals {
  name = "intern-task-app"

  app_src    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_src}/Dockerfile")

  # Read from the Dockerfile, so the security group, the host firewall and the
  # output cannot drift from the port the app really uses.
  app_port = tonumber(regex("(?m)^EXPOSE\\s+(\\d+)", local.dockerfile)[0])

  ssh_enabled = var.admin_ssh_public_key != null

  user_data = "#cloud-config\n${yamlencode({
    users = [merge(
      {
        name        = var.admin_username
        sudo        = "ALL=(ALL) NOPASSWD:ALL"
        shell       = "/bin/bash"
        lock_passwd = true
      },
      local.ssh_enabled ? { ssh_authorized_keys = [var.admin_ssh_public_key] } : {},
    )]

    package_update = true
    packages       = ["docker.io", "ufw"]

    # The real app, embedded from the other task's folder.
    write_files = [
      {
        path    = "/opt/${local.name}/Dockerfile"
        content = local.dockerfile
      },
      {
        path    = "/opt/${local.name}/app/app.py"
        content = file("${local.app_src}/app/app.py")
      },
      {
        path    = "/etc/systemd/system/${local.name}.service"
        content = templatefile("${path.module}/templates/app.service.tftpl", { name = local.name })
      },
    ]

    runcmd = concat(
      [
        ["ufw", "default", "deny", "incoming"],
        ["ufw", "default", "allow", "outgoing"],
        ["ufw", "allow", "${local.app_port}/tcp"],
      ],
      local.ssh_enabled ? [
        ["ufw", "allow", "from", var.ssh_cidr, "to", "any", "port", "22", "proto", "tcp"],
      ] : [],
      [
        ["ufw", "--force", "enable"],
        ["systemctl", "daemon-reload"],
        ["systemctl", "enable", "--now", "docker.service"],
        ["systemctl", "enable", "--now", "${local.name}.service"],
      ],
    )
  })}"
}

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = local.user_data

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    encrypted = true
  }

  tags = { Name = local.name }

  # First boot downloads packages and the base image, so the route to the
  # internet and the egress rules must exist before the instance starts.
  depends_on = [
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.web,
  ]

  lifecycle {
    # cloud-init reads user_data once, at first boot. A later change could never
    # reach this instance, so it must not replace (or stop/start) it either.
    # To roll out a new version on purpose:
    #   terraform apply -replace=aws_instance.app
    ignore_changes = [user_data]
  }
}
