variable "region" {
  description = "AWS region; the default AMI is an Ubuntu 24.04 amd64 example for us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 amd64 AMI; verify availability in the chosen region before any real deployment."
  type        = string
  default     = "ami-04b4f1a9cf54c11d0"
}

variable "ssh_cidr" {
  description = "Explicit trusted IPv4 CIDR for the security group's SSH rule. The host firewall intentionally blocks SSH."
  type        = string
  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && try(tonumber(split("/", var.ssh_cidr)[1]) >= 1, false)
    error_message = "Supply a valid restricted IPv4 CIDR, such as your public IP with /32; /0 is forbidden."
  }
}

variable "tags" {
  description = "Additional resource tags; useful for testing unrelated configuration changes."
  type        = map(string)
  default     = {}
}
