# Solution notes — Atomity take-home tasks

## Task 1: Docker and Kubernetes

- The Docker image uses the small official `python:3.12-slim` base image and runs the supplied dependency-free Python service as UID/GID 10001.
- The Dockerfile sets `PORT=8080`. Kubernetes uses the same port for the container, both HTTP probes, and the Service target; the Service exposes port 80.
- `IfNotPresent` is appropriate because the task asks for a locally built image loaded into kind, not an image pulled from a registry.
- The Deployment has readiness and liveness probes against `/healthz`, resource requests/limits, a read-only root filesystem, dropped Linux capabilities, and no mounted service-account token.

## Task 2: Terraform and host bootstrap

- The module creates a VPC, Internet Gateway, public subnet, default route to the Internet Gateway, and route-table association. The subnet assigns public IPs on launch.
- The security group permits SSH only from the required `ssh_cidr` `/32` input and the app port from the internet. Outbound traffic is allowed for package installation and image build.
- `user_data` embeds the actual `app.py` and the task-1 Dockerfile, installs Docker/firewalld, builds the same image, and starts it using a systemd unit.
- The container uses host networking so inbound traffic is evaluated by the host firewall. The firewalld default zone is `drop`; only the app listening port is opened on the host. SSH is restricted in the EC2 security group as required by the task.
- `lifecycle.ignore_changes = [user_data]` prevents Terraform from replacing a running instance when bootstrap text changes. This is deliberate because cloud-init is a first-boot process; applying changed bootstrap instructions requires an intentional instance replacement.

## Terraform CI fixes

- The original workflow ran `terraform validate` from the repository root, where there is no Terraform module, and did not initialize the module first. The corrected workflow sets its working directory to `intern-task-terraform/terraform`, initializes with `-backend=false`, then runs formatting and validation.
- The original path filters did not include changes to the workflow itself or the Dockerfile/app source embedded by `user_data`. Those paths are now included so relevant changes trigger CI.

## Local verification commands

App task (requires Docker, kind, kubectl, and curl):

```bash
cd intern-task-app
docker build -t intern-task-app:local .
kind create cluster --name intern-task
kind load docker-image intern-task-app:local --name intern-task
kubectl apply -f k8s/
kubectl rollout status deployment/intern-task-app --timeout=60s
kubectl port-forward svc/intern-task-app 8080:80
# In another terminal:
curl -sf localhost:8080/healthz
curl -sf localhost:8080/
```

Terraform task (requires Terraform 1.12 and internet access to initialize the provider; no AWS account is needed):

```bash
cd intern-task-terraform/terraform
export AWS_ACCESS_KEY_ID=fake
export AWS_SECRET_ACCESS_KEY=fake
export AWS_DEFAULT_REGION=us-east-1
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan -var='ssh_cidr=203.0.113.10/32'
terraform plan -var='ssh_cidr=203.0.113.10/32'
```

The sample AMI ID is only a plausible default for the exercise and should be checked for the chosen region before any real deployment. The commands above are intended for validation/planning only; do not apply this configuration without reviewing its costs and security settings.
