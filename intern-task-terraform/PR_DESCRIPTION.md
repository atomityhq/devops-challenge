# Run intern-task-app on EC2 and fix Terraform CI

## Infrastructure

This module places one Ubuntu instance in a VPC with a public subnet.
The subnet's route table sends internet traffic through an internet
gateway. The instance gets a public IPv4 address and waits for the route
table association before first boot so it can download Docker and the
Python base image.

The security group allows inbound TCP 5000 from anywhere and SSH from
one required IPv4 CIDR. The host firewall has a stricter role. It allows
only TCP 5000, so SSH remains blocked on the host. Docker uses host
networking to keep incoming app traffic subject to UFW.

Cloud-init creates a non-root administrator with passwordless sudo,
installs Docker, and builds the app from the first task's Dockerfile and
Python source embedded by Terraform. A systemd unit starts the container
immediately, restarts it on exit, and starts it again after a reboot.
The module outputs the public IP and app port.

## First-boot behavior

I scoped Terraform's `ignore_changes` rule to `user_data`. Cloud-init
runs the bootstrap at first boot, so changing that script later would
leave the running app out of sync with the new instructions. Terraform
uses the latest script when creating an instance and preserves the
original on subsequent plans. Rolling out an updated image to an existing
host requires a separate deployment or intentional replacement.

## CI repairs

- The job ran from the repository root, where validation could pass
  without loading the module. All Terraform commands now run in
  `intern-task-terraform/terraform`.
- A fresh runner lacked the provider needed for validation. The workflow
  now initializes Terraform with the backend disabled before validating.
- The path filters missed changes to the workflow and the two app files
  used in the bootstrap. Those paths now trigger checks on PRs and pushes
  to `main`.

## Verification

I ran Terraform 1.12.0 with fake AWS credentials and AWS provider 5.100.0.
The registry returned intermittent HTTP 404 responses, so I initialized
from a local mirror after matching the package checksum to HashiCorp's
published digest.

- `terraform fmt -check -recursive`, `terraform validate`, and actionlint passed.
- I ran `terraform plan` with `203.0.113.10/32` and `198.51.100.8/32` as
  the SSH source. Both empty-state plans showed seven additions and the
  same bootstrap digest. Missing input, IPv6, and IPv4 `/0` failed validation.
- `terraform test -verbose` used mock state to verify that changing the
  SSH CIDR updated only the security group in place. A separate local
  mock test changed the bootstrap and confirmed the instance ID and
  original user data stayed the same.
- The rendered script passed `bash -n` and ShellCheck. The embedded files
  matched their originals byte for byte, and `systemd-analyze verify`
  accepted the unit.

These were local checks. EC2 launch and reboot behavior remain untested
on AWS. `intern-task-terraform/GUIDE.md` includes the commands to repeat
the plans and mock test.
