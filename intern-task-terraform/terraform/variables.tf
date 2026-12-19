
variable "ami_id" {
  description = "ami id, default = ubuntu26.04 LTS for eu-south-2 region, amd cpu"
  type        = string
  default     = "ami-0eddd20b1506a9b69"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "app_port" {
  description = "app_port type"
  type        = string
  default     = "8080"
}

variable "ssh_allowed_cidr" {
  description = "cidr block allowed to access ssh"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && var.ssh_allowed_cidr != "0.0.0.0/0"
    error_message = "Provide a valid IPv4 CIDR for SSH access. (example: 203.0.113.0/24)"
  }
}
