# intern-task-terraform: what was done

I wrote a Terraform module that describes one EC2 instance running the
`intern-task-app` container, and I fixed the broken CI pipeline.
Nothing is deployed for real. It only has to be valid and make sense.

## Files added

### `terraform/versions.tf`
Sets the Terraform and AWS provider versions, and the `provider "aws"` block.
The three `skip_*` arguments let `terraform plan` work with fake credentials,
because nobody has a real AWS account here.

### `terraform/variables.tf`
The inputs of the module.
- `ssh_cidr` has no default and must not be `0.0.0.0/0`. There is no safe
  default for "my IP", and a wrong default would be dangerous.
- Everything else (region, AMI, instance type, CIDRs, user name) has a
  sensible default so you can run it without extra setup.

### `terraform/main.tf`
The actual infrastructure:
- **Network**: a VPC, a subnet, an internet gateway, a route table sending
  `0.0.0.0/0` to the gateway, and the association with the subnet. Without
  the route and the gateway, a subnet is not really public.
- **Security group**: SSH only from `ssh_cidr`, the app port from anywhere,
  nothing else inbound.
- **EC2 instance**: runs the `user_data` script. It has
  `user_data_replace_on_change = false` because cloud-init only runs at
  first boot, so a changed script can never be applied to a running
  instance. Without this, an unrelated change could make Terraform
  destroy and recreate it.
- The app port is read from `intern-task-app`'s Dockerfile, so the two can't
  get out of sync.

### `terraform/user_data.yaml.tftpl`
The cloud-init script that runs on first boot. It:
1. creates a non-root user with passwordless sudo
2. installs Docker
3. writes the app's Dockerfile and `app.py` onto the instance
4. sets up the `ufw` firewall: deny everything inbound except the app port
   and SSH from the admin CIDR
5. builds the image and runs it as a systemd service that restarts on
   failure and starts again after a reboot

### `terraform/outputs.tf`
Prints the instance's public IP and the app port.

### `terraform/.terraform.lock.hcl`
Pins the exact AWS provider version, so local runs and CI use the same one.

### `.gitignore`
Keeps `.terraform/`, state files and `*.tfvars` out of git.

## CI fix (`.github/workflows/intern-task-terraform-ci.yml`)

What was wrong and what I changed:
- Steps ran at the repo root, where there is no Terraform code. Now they run
  in `intern-task-terraform/terraform`.
- `terraform validate` ran without `terraform init`, so it had no provider
  to check against. I added `init -backend=false`.
- The workflow didn't run when it changed itself or when `intern-task-app/`
  changed, even though the module embeds that app. I added both paths.
- I added `permissions: contents: read` (least privilege) and a `concurrency`
  group so old runs are cancelled.

## How to check it

```bash
cd terraform
export AWS_ACCESS_KEY_ID=fake AWS_SECRET_ACCESS_KEY=fake AWS_DEFAULT_REGION=us-east-1
terraform fmt -check
terraform init
terraform validate
terraform plan -var ssh_cidr=203.0.113.7/32
```

Result: valid, `Plan: 10 to add`, `app_port = 5000`.

## Not verified

- I couldn't confirm that a second `plan` after an unrelated change shows no
  replacement, because that needs real state.
- I didn't boot the `user_data` script on a real VM.
