# Terraform Infrastructure — Implementation and Verification

## 1. Overview

This implementation defines an AWS infrastructure for running the Python application delivered in `intern-task-app`.

The infrastructure is designed and validated locally without an AWS account or actual cloud deployment.

## 2. Architecture

- VPC: `10.0.0.0/16`
- Public subnet: `10.0.1.0/24`
- Internet Gateway and associated public route table
- EC2 instance: `t3.micro` by default
- Public IPv4 address
- Application port: TCP 5000
- Encrypted 20 GiB gp3 root volume
- IMDSv2 enforced

## 3. Security

The security group restricts inbound SSH access to a required, validated IPv4 CIDR and permits public application access on TCP port 5000.

Outbound HTTP and HTTPS connections are permitted for package installation and container image downloads.

The host firewall uses UFW with a default-deny incoming policy and permits the application port only.

This intentionally follows the strict host firewall requirement. SSH is therefore blocked at the host level despite being restricted and permitted at the AWS security group level.

The application container runs as a non-root user with UID/GID 10001, all Linux capabilities dropped, and privilege escalation disabled.

## 4. Automated EC2 Bootstrap

Cloud-init is responsible for:

- Creating a non-root administrative user with passwordless sudo.
- Installing Docker, UFW and curl.
- Restoring the original Dockerfile and Python application.
- Configuring the host firewall.
- Building the application image.
- Enabling and starting the systemd-managed container.
- Checking both application HTTP endpoints.

Terraform embeds the original application files using `filebase64()` and renders the cloud-init configuration using `templatefile()`.

This avoids relying on an external repository or a previously merged pull request.

Docker host networking is used to allow direct filtering through the host firewall and avoid the UFW bypass associated with Docker port publishing. The trade-off is reduced network isolation compared with bridge networking.

## 5. Instance Lifecycle

The EC2 resource uses:

```hcl
lifecycle {
  ignore_changes = [user_data]
}
```

This preserves the initial bootstrap configuration for existing instances and prevents subsequent user_data changes from triggering instance replacement or interruption.

Updated bootstrap instructions are not automatically applied to existing instances. Other replacement-triggering resource changes remain possible.

## 6. CI Pipeline Corrections

Three structural issues were identified in the original workflow:

| Issue | Correction |
|---|---|
| Incorrect working directory | Set the Terraform module directory using job-level defaults |
| Missing provider initialization | Added terraform init before validation |
| Incomplete path filters | Included the workflow itself and application source dependencies |

Additional improvements include read-only repository permissions, non-interactive initialization and dependency lock file enforcement.

The original Terraform CI version, 1.12.0, was retained.

## 7. Local Verification

From the Terraform module directory:

```bash
export AWS_ACCESS_KEY_ID=fake
export AWS_SECRET_ACCESS_KEY=fake
export AWS_DEFAULT_REGION=us-east-1
export AWS_REGION=us-east-1
export AWS_EC2_METADATA_DISABLED=true

unset AWS_SESSION_TOKEN

terraform fmt -check -recursive
terraform init
terraform validate

terraform plan -input=false \
  -var='ssh_cidr=203.0.113.10/32'

terraform plan -input=false \
  -var='ssh_cidr=203.0.113.20/32'

terraform test \
  -filter=tests/lifecycle.tftest.hcl \
  -verbose
```

Both real-provider plans completed successfully using fictional credentials:

```text
Plan: 11 to add, 0 to change, 0 to destroy.
```

The automated mock-provider lifecycle test completed successfully:

```text
Plan: 0 to add, 1 to change, 0 to destroy.

Success! 2 passed, 0 failed.
```

Only the SSH ingress rule changed in the simulated existing infrastructure.

An additional temporary test was performed using an override that appended a CIDR-dependent revision comment to user_data. Both test runs passed, confirming that the existing user_data and simulated instance public IP were preserved. This temporary test was not included in the committed module.

## 8. Observed Verification Results

| Verification | Result |
|---|---|
| Terraform format check | Passed |
| Terraform initialization | Passed |
| Terraform validation | Passed |
| AWS provider version | 6.75.0 |
| Initial execution plan | 11 additions |
| Second execution plan | 11 additions |
| Mock lifecycle tests | 4 successful test runs across two scenarios |
| Cloud-init schema validation | Passed |
| Rendered user_data size | 3,533 bytes |
| Embedded Dockerfile comparison | Byte-for-byte identical |
| Embedded Python source comparison | Byte-for-byte identical |
| Bash syntax validation | Passed |
| systemd unit validation | Passed |
| Docker image reconstruction | Passed |
| Docker host networking | Passed |
| Application health endpoint | HTTP 200 |
| Application root endpoint | HTTP 200 |
| Container runtime user | UID/GID 10001 |
| Clean CI environment with Terraform 1.12.0 | All commands passed |

## 9. Validation Scope and Limitations

No actual AWS resources were provisioned.

The AMI ID is an example value suitable for this non-deployment challenge; its current availability was not independently verified.

The complete cloud-init bootstrap, effective UFW filtering and systemd persistence following an EC2 reboot were not tested on a live instance.

The GitHub Actions commands were reproduced successfully in a clean Docker environment using Terraform 1.12.0. Actual GitHub-hosted workflow execution remains to be verified after publication.

Mock-provider tests validate Terraform configuration behavior without demonstrating the complete behavior of the live AWS API.

## 10. Conclusion

The implementation provides a reproducible, security-conscious Terraform configuration that integrates the original Task 1 application, addresses the user_data lifecycle requirement and corrects the structural issues of the Terraform CI pipeline.
