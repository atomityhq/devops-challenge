variable "aws_region" {
  description = "AWS region to plan against."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = <<-EOT
    AMI for the instance. Defaults to a plausible Ubuntu 24.04 LTS (x86_64)
    image id for us-east-1. Nothing here is ever launched, and the AMI is
    account/region specific anyway, so a real deployment would pass its own -
    but a default that looks like a real id keeps the module self-contained.
    The user_data below is written for Ubuntu (apt, ufw), so if you swap this
    for Amazon Linux the bootstrap script has to change with it.
  EOT
  type        = string
  default     = "ami-0e86e20dae9224db8"
}

variable "instance_type" {
  description = "Instance size. t3.micro is enough for one small Python container and is free-tier eligible."
  type        = string
  default     = "t3.micro"
}

variable "project_name" {
  description = "Prefix used for resource names and the Name tag."
  type        = string
  default     = "intern-task-app"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the single public subnet. Must sit inside vpc_cidr."
  type        = string
  default     = "10.20.1.0/24"
}

variable "availability_zone" {
  description = <<-EOT
    Availability zone for the subnet. Null (the default) lets AWS choose one in
    the region. It is a plain variable rather than a data source on purpose: a
    data source would call DescribeAvailabilityZones during plan, and this
    module has to plan with fake credentials without touching the AWS API.
  EOT
  type        = string
  default     = null
}

variable "app_port" {
  description = <<-EOT
    The port the app listens on. This is not a free choice: intern-task-app's
    Dockerfile pins PORT=8080 (the app itself defaults to 5000, the image
    overrides it), and the k8s manifests and probes all use 8080. It is a
    variable so the module stays reusable, but changing it without changing the
    Dockerfile and the k8s manifests first will produce a host that is open on a
    port nothing listens on.
  EOT
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port > 1024 && var.app_port <= 65535
    error_message = "app_port must be above 1024 (the container runs as an unprivileged user) and at most 65535."
  }
}

variable "app_user" {
  description = "Name of the non-root user created on the instance with passwordless sudo."
  type        = string
  default     = "intern"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.app_user))
    error_message = "app_user must be a valid, non-root Linux user name (lowercase, starts with a letter or underscore, max 32 chars)."
  }
}

variable "ssh_cidr" {
  description = <<-EOT
    CIDR allowed to reach SSH (tcp/22). Deliberately has NO default: there is no
    sensible default for "the operator's IP", and defaulting to 0.0.0.0/0 would
    silently open SSH to the internet. Pass your own address, e.g.
    "203.0.113.10/32" (a /32 for one host, or your provider's egress range).
  EOT
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0))
    error_message = "ssh_cidr must be a valid CIDR block, e.g. 203.0.113.10/32."
  }

  validation {
    condition     = var.ssh_cidr != "0.0.0.0/0" && var.ssh_cidr != "::/0"
    error_message = "ssh_cidr must not be 0.0.0.0/0 or ::/0 - SSH open to the whole internet is exactly what this task rules out."
  }
}

variable "tags" {
  description = "Extra tags applied to every resource."
  type        = map(string)
  default     = {}
}
