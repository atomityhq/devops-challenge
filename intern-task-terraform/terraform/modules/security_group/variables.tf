variable "name" { type = string }
variable "vpc_id" { type = string }
variable "app_port" { type = number }

variable "ssh_cidrs" {
  type = set(string)

  validation {
    condition     = alltrue([for c in var.ssh_cidrs : can(cidrnetmask(c)) && can(regex("/(2[4-9]|3[0-2])$", c))])
    error_message = "Each SSH CIDR must be an IPv4 CIDR between /24 and /32."
  }
}
