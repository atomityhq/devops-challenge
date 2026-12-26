variable "region" {
  description = "AWS region used for the offline plan."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Plan-only AMI placeholder. Use an actual Amazon Linux 2023 x86_64 AMI in the selected region if ever deploying."
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "instance_type" {
  description = "EC2 instance size."
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Name tag, useful for testing a non-bootstrap change."
  type        = string
  default     = "intern-task-app"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 CIDR allowed to connect to SSH, preferably a single IP /32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "Provide a valid restricted IPv4 CIDR; a /0 network is not allowed for SSH."
  }
}

variable "key_name" {
  description = "Optional existing EC2 key pair for a real launch; not needed for the offline plan."
  type        = string
  default     = null
}
