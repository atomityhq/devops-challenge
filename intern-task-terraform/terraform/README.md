# EC2 application module

Run from `intern-task-terraform/terraform` with the sibling `intern-task-app` checkout present. This assessment is for planning only. `init` downloads the locked AWS provider; the configuration does not look up an AMI or other resources through AWS APIs.

```sh
export AWS_ACCESS_KEY_ID=fake AWS_SECRET_ACCESS_KEY=fake
export AWS_DEFAULT_REGION=us-east-1 AWS_EC2_METADATA_DISABLED=true
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -var='ssh_cidr=203.0.113.10/32'
```

The example IP is reserved for documentation. `ssh_cidr` must be a canonical IPv4 network other than `/0`. The default `ami_id` is a [Canonical Ubuntu 24.04 amd64 image](https://cloud-images.ubuntu.com/locator/ec2/) for `us-east-1`. If changing `aws_region`, select a matching Ubuntu AMI and compatible `instance_type`.

## Network and first boot

- The public subnet uses an explicit route table association and an internet gateway. Only the instance requests a public IPv4 address. It waits for the route and HTTP/HTTPS egress rules so apt and Docker can download packages and images. DNS uses the VPC resolver.
- The security group permits TCP 22 from `ssh_cidr` and TCP 8080 from any IPv4 address. **SSH is not reachable end to end**: UFW only opens TCP 8080, as required by the host firewall rule. No SSH key or password is installed for `appadmin`.
- Cloud-init creates `appadmin` with passwordless sudo, installs Docker and builds `intern-task-app:local` from the embedded Dockerfile and `app/app.py`. Base64 preserves file bytes; it does not hide secrets. Keep the rendered script under EC2's 16 KiB raw user-data limit.
- `intern-task-app.service` runs Docker in the foreground, removes stale containers, restarts on exit and starts at boot. The image runs as `appuser`. Host networking keeps incoming traffic on the host firewall's input path instead of Docker's published-port forwarding path. The trade-off is sharing the host network namespace and port space. The container drops all capabilities and cannot gain privileges. Bootstrap checks `/healthz` after starting the service.

## Bootstrap changes

The [AWS provider v6.75.0](https://registry.terraform.io/providers/hashicorp/aws/6.75.0/docs/resources/instance#user_data) defaults `user_data_replace_on_change` to `false`: edits normally stop and start the instance rather than replace it. Neither a restart nor an update to the stored user data reruns this first-boot script. `ignore_changes = [user_data]` therefore leaves an existing instance running, while new instances get the current script. To roll out changes to the script or embedded application, deliberately replace the instance or deploy the update separately.

Repeated plans against empty state only show creation. To test the lifecycle offline, use `terraform test` with `mock_provider "aws"` and a shared `state_key`: seed mock state from a copy with a prior template, then plan the current module against it. The instance should be a no-op both before and after changing only `ssh_cidr`.
