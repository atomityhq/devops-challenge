# Terraform Infrastructure Implementation

## 1. Overview

This implementation provisions the infrastructure required to host the containerized Python application developed in Task 1.

The infrastructure is defined using Terraform and the AWS provider. The EC2 instance is designed to configure itself entirely through cloud-init without requiring manual SSH configuration or Terraform provisioners.

The implementation supports offline infrastructure planning using fake AWS credentials, as required by the challenge.

## 2. Infrastructure Architecture

The Terraform module defines ten infrastructure resources:

- One Virtual Private Cloud (VPC).
- One public subnet.
- One Internet Gateway.
- One public route table.
- One route table association.
- One security group.
- Two ingress security group rules.
- One egress security group rule.
- One EC2 instance.

The public subnet assigns public IPv4 addresses and has a default route through the Internet Gateway.

## 3. Application Integration

Rather than deploying a generic web server or downloading application files from an external repository, Terraform reads the actual Dockerfile and Python source from Task 1.

The application files are Base64-encoded and embedded into the cloud-init template. During instance initialization, these files are decoded and restored before the Docker image is built.

The application port is derived directly from the Dockerfile's EXPOSE instruction, ensuring consistency between the application, security group, firewall, systemd service and Terraform outputs.

## 4. Instance Bootstrapping

The cloud-init script is designed to perform the following operations:

1. Install Docker, UFW, sudo and curl.
2. Create a dedicated non-root administrative user.
3. Configure passwordless sudo and validate the sudoers configuration.
4. Enable and start Docker.
5. Restore the original application source and Dockerfile.
6. Build the application container image.
7. Configure the host firewall.
8. Create and enable a systemd service.
9. Start the application container.
10. Verify application responsiveness through the health endpoint.

The systemd service is configured to restart the application automatically following process failures and host reboots.

## 5. Security Decisions

### Network Security

The security group permits incoming SSH connections only from a required, user-defined IPv4 CIDR.

Variable validation prevents unrestricted SSH access from 0.0.0.0/0.

Application traffic is permitted on TCP port 5000. Outbound connectivity is permitted to support package installation and container image downloads.

### Host Firewall

UFW is configured to deny incoming connections by default and permit the application port.

Docker host networking is used to avoid the firewall bypass behavior associated with Docker-published bridge-network ports.

Although the AWS security group permits restricted SSH access, the host firewall intentionally blocks incoming SSH to satisfy the requirement that only the application port is reachable at the host level.

Host networking reduces container network isolation, which is an accepted trade-off for this single-container implementation.

### Instance Security

The EC2 configuration includes:

- IMDSv2 enforcement.
- Encrypted GP3 root storage.
- A dedicated non-root administrative user.
- A non-root application container inherited from Task 1.

## 6. EC2 Lifecycle Management

The EC2 resource explicitly configures:

```hcl
user_data_replace_on_change = false
```

This prevents changes to user data from independently forcing instance replacement.

This setting does not cause cloud-init to execute updated bootstrap instructions automatically on an existing instance. Updating user data may still require a stop/start operation, and subsequent application updates require a separate deployment mechanism.

## 7. CI Pipeline Diagnosis and Correction

The original GitHub Actions workflow contained two primary structural problems.

### Incorrect Working Directory

Terraform commands were executed from the repository root instead of the Terraform module directory.

The corrected workflow sets the default working directory to:

```text
intern-task-terraform/terraform
```

### Missing Provider Initialization

The original workflow attempted to validate Terraform without initializing the required providers.

The corrected workflow includes:

```bash
terraform init -backend=false -input=false
```

### Additional Improvements

The workflow also includes:

- Read-only repository permissions.
- Path filters covering the Terraform module.
- Path filters covering the dependent application.
- Path filters covering changes to the workflow itself.
- Descriptive names for individual CI steps.

CI remains limited to formatting and validation, as specified by the challenge.

## 8. Local Verification

The infrastructure was tested using Terraform with fake AWS credentials.

```bash
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -var-file=terraform.tfvars.example
```

The complete infrastructure plan produced:

```text
Plan: 10 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + app_port  = 5000
  + public_ip = (known after apply)
```

## 9. Automated Infrastructure Testing

Terraform's native testing framework was used with a mocked AWS provider.

The tests verify:

- EC2 user data replacement configuration.
- Public subnet IP assignment.
- Application port consistency.
- EC2 instance identity following an unrelated SSH CIDR change.

The subsequent mocked plan produced:

```text
Plan: 0 to add, 1 to change, 0 to destroy.
```

The automated test results were:

```text
Success! 2 passed, 0 failed.
```

No real AWS infrastructure was provisioned.

## 10. Cross-Platform Compatibility

During bootstrap verification, Windows CRLF line endings caused a Bash syntax error.

The issue was resolved by converting the shell template to LF line endings and normalizing the rendered user data within Terraform.

The generated bootstrap script was subsequently checked using Bash inside an Ubuntu Docker container.

The syntax verification completed successfully with exit code 0.

## 11. Limitations

- No real AWS infrastructure was deployed.
- Cloud-init, systemd and firewall behavior have not been runtime-tested on an EC2 instance.
- Instance replacement behavior was tested using mocked infrastructure rather than live AWS resources.
- The example SSH CIDR is reserved for documentation and must be replaced for a real deployment.
- The example AMI must be verified before any real deployment.
- GitHub Actions execution remains to be verified remotely.

## 12. Conclusion

The implementation integrates the original containerized application with Terraform-managed AWS infrastructure, automated instance bootstrapping, restricted network access, lifecycle configuration and a corrected CI pipeline.

Local infrastructure planning, automated Terraform tests and bootstrap syntax verification completed successfully without provisioning real cloud resources.