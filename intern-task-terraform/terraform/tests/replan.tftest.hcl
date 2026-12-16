mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "first_boot" {
  command = apply
}

run "change_ssh_cidr" {
  command = plan

  variables {
    ssh_cidr = "203.0.113.11/32"
  }

  assert {
    condition     = output.public_ip == run.first_boot.public_ip
    error_message = "The security group update must preserve the instance's public IP."
  }
}
