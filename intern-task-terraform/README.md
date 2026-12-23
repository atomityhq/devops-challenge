# Intern Task 2 – AWS Infrastructure with Terraform

## Overview

This project provisions AWS infrastructure for the Intern Task application using Terraform. It is designed for local validation and planning only; no AWS deployment or credentials are required.

## Infrastructure

Terraform defines:

- VPC and public subnet.
- Internet Gateway and public route table.
- Security group with restricted SSH access and application access on port **8080**.
- EC2 instance with a public IP.

## Application Bootstrap

The EC2 instance uses `user_data` to:

1. Create a non-root administrator with passwordless sudo.
2. Install Docker and the host firewall.
3. Build the actual application image using the Task 1 Dockerfile and source code.
4. Run the container through a systemd service.
5. Configure firewall rules and enable the service at startup.

## Security and Design

- SSH is restricted to a configurable IPv4 `/32` CIDR.
- Application traffic is allowed on port 8080.
- The container runs as a non-root user.
- No Terraform provisioners are used.
- `user_data_replace_on_change = false` prevents user-data changes from automatically forcing EC2 replacement.

## Outputs

- `ec2_public_ip` – EC2 public IP address.
- `app_port` – Application port (8080).

## Validation

Run from the `terraform/` directory:

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan -var="ssh_allowed_cidr=203.0.113.10/32"
```

The example CIDR is reserved for documentation and local planning.

**Do not run `terraform apply`.**

## GitHub Actions

The workflow `.github/workflows/intern-task-terraform-ci.yml` checks Terraform formatting and validates the configuration. It runs for relevant pull requests and pushes.