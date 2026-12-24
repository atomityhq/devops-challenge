variable "name" { type = string }
variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "app_port" { type = number }
variable "ssh_cidrs" { type = set(string) }
variable "dockerfile" { type = string }
variable "app_source" { type = string }

variable "ssh_public_key" {
  type = string

  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256) ", var.ssh_public_key))
    error_message = "ssh_public_key must be an OpenSSH public key."
  }
}
