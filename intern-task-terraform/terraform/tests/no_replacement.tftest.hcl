# Stateful test: create everything once, then change ssh_cidr, which changes both the
# security group rule and the rendered user_data (its ufw rule), and plan again.
# The mock provider needs no AWS account. ignore_changes is applied by Terraform
# itself, before the provider is asked, so the mock proves it for real.
mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "create" {
  command = apply
}

run "change_user_data_and_unrelated_rule" {
  command = plan

  variables {
    ssh_cidr = "198.51.100.7/32"
  }

  assert {
    condition     = aws_instance.app.id == run.create.instance_id
    error_message = "The instance would be replaced."
  }

  assert {
    condition     = aws_instance.app.user_data != local.user_data
    error_message = "The new user_data would be pushed to the running instance."
  }
}
