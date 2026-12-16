# Follow the app from Terraform to EC2

The goal is to review a plan locally. You need Terraform 1.12.0 and the
repository checkout, including the first task. The checks below use fake
credentials and a mock provider. Stop after the checks to avoid creating
infrastructure.

## 1. Start with the inputs

Open [variables.tf](terraform/variables.tf). The defaults describe a
`t3.micro` running Ubuntu in `us-east-1`. AMI IDs are region-specific, so
choose a matching Ubuntu AMI if you change the region.

You supply the IPv4 network allowed through the security group's SSH rule.
For a plan, `203.0.113.10/32` represents one example address. A `/0` would
allow every IPv4 address, so validation rejects it.

## 2. Trace one request

Read [main.tf](terraform/main.tf) from the VPC down to the instance.

1. The VPC contains the subnet. The route table association gives that
   subnet a default route through the internet gateway.
2. The instance receives a public IPv4 address. It waits for the route
   table association so first boot can download packages and image layers.
3. The security group admits TCP 5000 from anywhere and TCP 22 from the
   supplied CIDR. The host firewall then admits only TCP 5000. Even a client
   in the SSH range cannot SSH through the host firewall.
4. The Python process listens directly on port 5000 through Docker host
   networking. The Kubernetes Service from task one plays no role on EC2.

The two outputs are the public IP, which AWS assigns at launch, and the
app port, which is already known when you run a plan.

## 3. Read the first-boot script

Terraform reads the [Dockerfile](../intern-task-app/Dockerfile) and
[Python source](../intern-task-app/app/app.py) from this checkout. It
encodes their bytes as base64 so shell quoting cannot change the contents
when inserting them into [the bootstrap template](terraform/bootstrap.sh.tftpl).

On first boot, cloud-init runs that script as root. It creates `appadmin`
with passwordless sudo, installs Docker and UFW, configures the firewall,
and restores the files under `/opt/intern-task-app`. Docker builds the
image using the same directory layout as task one.

The script enables and starts a systemd unit. Docker runs in the foreground
so systemd can track the process and restart it if it exits. At reboot,
systemd starts the unit after Docker and UFW. The existing local image
is reused.

## 4. Check the plan locally

From the repository root, run these commands in a fresh terminal. Keep
the fake credentials confined to this session.

```bash
cd intern-task-terraform/terraform
export AWS_ACCESS_KEY_ID=fake
export AWS_SECRET_ACCESS_KEY=fake
export AWS_DEFAULT_REGION=us-east-1

terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform plan -var='ssh_cidr=203.0.113.10/32'
terraform plan -var='ssh_cidr=198.51.100.8/32'
terraform test -verbose
```

In the plan, look for seven resources, one instance, two inbound rules,
and `app_port = 5000`. Each plan starts from empty state, so both show
seven additions. Planning alone never saves a running instance.

## 5. Check what happens to an existing instance

The [mock test](terraform/tests/replan.tftest.hcl) creates temporary
in-memory state and changes the SSH source. In the second run, look for
one in-place security group update and zero resources to add or destroy.

AWS provider 5.100.0 normally stops and starts an instance when its
`user_data` changes. Setting `user_data_replace_on_change` to true would
replace the instance instead. See the [provider's instance documentation](https://github.com/hashicorp/terraform-provider-aws/blob/v5.100.0/website/docs/r/instance.html.markdown#argument-reference).

Here, the instance lifecycle ignores changes to `user_data` after creation.
That avoids both a restart and a replacement for a script that cloud-init
runs only at first boot. Editing the embedded app updates the bootstrap
for future instances. An existing instance needs a deliberate redeployment
to pick up that change.

## 6. Follow the CI checks

The [workflow](../.github/workflows/intern-task-terraform-ci.yml) checks
formatting, initializes providers, and validates the module from its own
directory. The plans and mock test above cover behavior beyond those CI
checks.
