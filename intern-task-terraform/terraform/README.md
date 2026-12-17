# Validate the EC2 module without AWS

From `intern-task-terraform/terraform/`, use Terraform 1.12:

```bash
terraform init -backend=false -input=false
terraform fmt -check -recursive
terraform validate
AWS_ACCESS_KEY_ID=fake AWS_SECRET_ACCESS_KEY=fake AWS_EC2_METADATA_DISABLED=true terraform plan \
  -input=false -refresh=false -var='ssh_cidr=192.0.2.14/32'
terraform test -verbose
```

Use a shell without existing AWS profiles or session tokens. The address in the command is for documentation only. The provider versions are locked. The plan and mocked tests do not create AWS resources. Do not run `terraform apply` for this exercise.

## What the module does

- EC2 gets a public IPv4 address, and its subnet has a default route through the VPC's internet gateway.
- The security group accepts HTTP on the port declared in the app Dockerfile and SSH only from a required IPv4 CIDR. The host firewall follows the separate app-only rule: it blocks new inbound SSH even from that CIDR. Docker-forwarded ingress must be for the app's published port.
- Cloud-init creates a password-locked non-root `appoperator` user with passwordless sudo, installs Docker and nftables, and builds the actual app from the adjacent Dockerfile and source. Systemd starts the container after Docker and the firewall, including after reboot.
- `ignore_changes = [user_data]` keeps changes to first-boot content from changing an existing instance. That is intentional: cloud-init will not run those steps again on an existing host. The mocked re-plan changes a tag and shows an in-place update rather than replacement.

## CI changes

The checks used to run in the repository root and never installed the AWS provider. They now run from this folder and initialize the locked provider before `validate`. Edits to the workflow itself or to the referenced app also trigger the checks.
