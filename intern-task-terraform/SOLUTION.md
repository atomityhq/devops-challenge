# Infrastructure solution

The module creates seven resources: VPC, public subnet, internet gateway,
public route table, subnet association, security group and one EC2 instance.
A default route to the gateway and an assigned public IPv4 address make the
instance internet-reachable. No AWS deployment is needed for this challenge.

## Bootstrap and service

The default AMI is an illustrative Ubuntu 24.04 amd64 image in `us-east-1`.
A real deployment must verify that AMI and its region. Cloud-init installs
Ubuntu's Docker package, UFW and sudo, creates `appops` with a validated
passwordless sudo rule, and decodes the **actual sibling Dockerfile and
app.py** into `/opt/intern-task-app`. No duplicated application or remote
branch download can drift from the submitted source.

The script builds `intern-task-app:local`, installs the systemd unit, reloads
systemd and enables **and starts** it. Docker and the unit are enabled for
reboots. Docker runs in the foreground under systemd with `Restart=always`;
there is no competing Docker restart policy. The application remains non-root
inside the container and runs with a read-only root filesystem, no added
capabilities, and CPU/memory limits.

The service uses host networking, so incoming app traffic traverses the host
INPUT firewall. UFW denies incoming/routed traffic and allows only TCP 5000,
while preserving normal outbound traffic and replies. This avoids published
Docker ports bypassing UFW. See [Docker's firewall documentation](https://docs.docker.com/engine/network/packet-filtering-firewalls/).

The security group permits TCP 5000 globally and TCP 22 only from the required
`ssh_cidr` variable. Invalid CIDRs, IPv6 and `/0` are rejected. The host's
stricter app-only rule intentionally blocks SSH even from that CIDR; the two
requirements describe different layers. No SSH key is provisioned. If remote
administration were desired, that would require an explicit policy change.

## Stable instance lifecycle

`user_data` is deterministic: it depends only on checked-in source, the
bootstrap template and port 5000. `lifecycle.ignore_changes = [user_data]`
keeps an existing instance's first-boot configuration unchanged when the
source changes. `user_data_replace_on_change = false` is also explicit.
With the pinned AWS provider, false alone can permit a stop/start on a
user-data change; it does not cause cloud-init to rerun. Ignoring changes
avoids that misleading update. To deploy new bootstrap/app code, deliberately
replace the instance with `terraform apply -replace=aws_instance.app` after
reviewing a real deployment plan. This challenge does not perform that action.

The regression test first creates mocked state, then plans an unrelated tag
change against it. This is stronger evidence than two plans against empty
state: the instance updates in place and its public address remains stable.
Mock tests do not verify AWS API behavior or execute cloud-init on a VM.

## CI repair (separate from the module)

1. Set the run working directory to the actual module, rather than validating
   the empty repository root.
2. Initialize provider plugins before validation, with backend disabled,
   noninteractive input, and the committed provider lockfile enforced.
3. Trigger on changes to the workflow itself and the embedded app inputs,
   in addition to the Terraform directory.
4. Give the workflow only read access to repository contents.

The required workflow still checks formatting and validation only. It does
not deploy infrastructure or claim runtime coverage.

## Reproduce without AWS

From `intern-task-terraform/terraform/` using Terraform 1.12.0:

```bash
export AWS_ACCESS_KEY_ID=fake
export AWS_SECRET_ACCESS_KEY=fake
export AWS_DEFAULT_REGION=us-east-1
terraform fmt -check -recursive
terraform init -backend=false -input=false -lockfile=readonly
terraform validate
terraform plan -input=false -var='ssh_cidr=203.0.113.10/32'
terraform test -verbose
```

The documentation-only SSH address is supplied explicitly for testing; it is
not a module default. The tests cover source embedding, baseline network
properties, a tag update against mocked state, and rejection of unrestricted
or invalid SSH CIDRs. State, plans, local variables and provider downloads are
excluded from version control. The provider's credential/account/region skip
flags permit fake-credential planning; no data sources call AWS.

## Verification evidence

[Passing isolated verification run](https://github.com/pranavt1wari/devops-challenge/actions/runs/50756275264)
confirms Terraform 1.12.0 formatting, readonly-lockfile initialization,
validation, a fake-credential plan with **7 to add, 0 to change, 0 to destroy**,
and **4 passing tests**. The existing mocked-state tag-change plan reports
**0 to add, 6 to change, 0 to destroy**, with the instance updated in place.
The runner also verifies that rendered bootstrap embeds the exact source,
fits within EC2's 16 KiB user-data limit and passes `bash -n`.

Formatting, validation, planning and all four tests also passed locally on
macOS. No AWS apply was performed and no actual EC2 boot, systemd reboot or
host-firewall packet test is claimed; those require a real VM environment.
