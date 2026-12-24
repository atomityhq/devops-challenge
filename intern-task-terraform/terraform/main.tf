locals {
  name = var.project_name

  common_tags = merge(
    {
      Name      = local.name
      ManagedBy = "terraform"
      Task      = "intern-task-terraform"
    },
    var.tags,
  )

  # The Dockerfile and app.py are read straight out of ../intern-task-app rather
  # than copied here. That is the point of "it just has to be the real thing":
  # there is exactly one copy of the app in the repo, so the instance builds the
  # same file the k8s task deploys, and a change there shows up as a user_data
  # change here. base64 keeps the shell from ever parsing Python or Dockerfile
  # syntax - no quoting, no heredoc nesting, no `$` expansion surprises.
  dockerfile_b64 = base64encode(file("${path.module}/../../intern-task-app/Dockerfile"))
  app_py_b64     = base64encode(file("${path.module}/../../intern-task-app/app/app.py"))

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    app_port       = var.app_port
    app_user       = var.app_user
    dockerfile_b64 = local.dockerfile_b64
    app_py_b64     = local.app_py_b64
  })
}

# -----------------------------------------------------------------------------
# Network: a VPC whose subnet is genuinely reachable from the internet.
#
# A CIDR block on its own means nothing. "Public" in AWS means the packets have
# a path in and a path out, which takes all four of:
#   1. an internet gateway attached to the VPC          -> a way to/from the net
#   2. a route table with 0.0.0.0/0 pointing at that IGW -> the path
#   3. that route table associated with the subnet       -> the path applies here
#   4. the instance holding a public IPv4 address        -> something to route to
# Skip any one and the subnet is private, however public the CIDR looks.
# -----------------------------------------------------------------------------
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, { Name = "${local.name}-vpc" })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, { Name = "${local.name}-igw" })
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.this.id
  cidr_block = var.subnet_cidr
  # Left to the variable so the module never calls AWS to look one up: a
  # `data "aws_availability_zones"` here would make `terraform plan` hit the EC2
  # API, which is exactly what the fake-credentials setup must not do. Null means
  # "let AWS pick an AZ in the region".
  availability_zone = var.availability_zone

  # (4): every instance launched here gets a public IPv4 by default. The
  # instance resource also sets associate_public_ip_address explicitly, so the
  # behaviour does not depend on this default alone.
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, { Name = "${local.name}-public" })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  # (2): the default route out of the VPC.
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = merge(local.common_tags, { Name = "${local.name}-public" })
}

# (3): without this association the subnet still uses the VPC's implicit main
# route table, which has no internet route - the classic "why is my public
# subnet not public" bug.
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# -----------------------------------------------------------------------------
# Security group: two inbound rules, nothing else.
#
#   tcp/22   <- var.ssh_cidr only (required variable, no default, and the
#               validation refuses 0.0.0.0/0)
#   tcp/8080 <- 0.0.0.0/0, because the app is the point of the instance
#
# Egress is open, and that is deliberate rather than sloppy: the bootstrap has
# to reach the Ubuntu and Docker package repositories and Docker Hub to install
# Docker and build the image. Restricting egress would be a separate, worthwhile
# exercise; doing it here would just break first boot.
# -----------------------------------------------------------------------------
resource "aws_security_group" "app" {
  name        = "${local.name}-app"
  description = "intern-task-app: SSH from the operator CIDR, app port from anywhere, nothing else"
  vpc_id      = aws_vpc.this.id

  tags = merge(local.common_tags, { Name = "${local.name}-app" })

  ingress {
    description = "SSH from the operator CIDR only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    description = "intern-task-app HTTP"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound for apt, Docker Hub and the image build"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# The instance.
# -----------------------------------------------------------------------------
resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  # No key_name on purpose: access is through the non-root user the bootstrap
  # creates, and no key pair is invented here. Real deployments pass a key_name
  # or use SSM Session Manager (which needs no inbound 22 at all).
  user_data = local.user_data

  # THE REPLACEMENT FIX.
  #
  # `user_data` is a ForceNew attribute in the AWS provider: cloud-init only
  # reads it once, at first boot, so AWS cannot apply a new one to a running
  # instance. The provider's conservative response is therefore to replace the
  # instance whenever the string changes - which means editing an unrelated tag,
  # or touching the Dockerfile, would destroy and recreate the host.
  #
  # `user_data_replace_on_change = false` says: keep the instance, update the
  # attribute in place, and accept that the running host still runs the old
  # script (which is the honest state of the world - AWS really cannot push it).
  # Chosen over `lifecycle { ignore_changes = [user_data] }` because
  # ignore_changes hides the change entirely: the plan would be silent, and the
  # drift between the template and what the host actually ran would be invisible.
  # With this argument the plan still shows an in-place update, so a reviewer can
  # see that the template changed and knows a rebuild/replace is a deliberate
  # action rather than a surprise. The cost is the same either way: no
  # replacement, and re-running the bootstrap on an existing host is something
  # you do on purpose.
  user_data_replace_on_change = false

  # IMDSv2 only: the instance token is required for metadata access, which shuts
  # the classic SSRF-to-credentials path.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 16
    delete_on_termination = true
    encrypted             = true
  }

  # The route and the association are separate resources from the IGW, so make
  # the ordering explicit instead of relying on the subnet reference alone: the
  # instance should not boot before its subnet can actually reach the internet,
  # otherwise the first `apt-get update` fails and user_data dies on boot.
  depends_on = [
    aws_internet_gateway.this,
    aws_route_table_association.public,
  ]

  tags = merge(local.common_tags, { Name = local.name })

  lifecycle {
    # The AMI id is a default that is never real; a real deployment would swap
    # it. Don't let that (or any later AMI bump) quietly destroy the host.
    ignore_changes = [ami]
  }
}
