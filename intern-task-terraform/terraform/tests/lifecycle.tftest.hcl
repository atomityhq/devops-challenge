# Every resource in this test is mocked. No AWS infrastructure is created.
mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "initial_mock_state" {
  command = apply

  assert {
    condition     = output.app_port == 5000 && aws_instance.app.associate_public_ip_address
    error_message = "The instance should use the app's port and have a public IPv4 address."
  }
}

run "rename_instance_only" {
  command = plan

  variables {
    instance_name = "intern-task-app-review"
  }

  assert {
    condition     = output.public_ip == run.initial_mock_state.public_ip
    error_message = "Renaming the instance must retain the existing instance IP."
  }
}

run "change_bootstrap_input" {
  command = plan

  variables {
    ssh_cidr = "203.0.113.11/32"
  }

  assert {
    condition     = output.public_ip == run.initial_mock_state.public_ip
    error_message = "An input change affecting first-boot user data must not replace the instance."
  }
}

run "reject_world_open_ssh" {
  command = plan

  variables {
    ssh_cidr = "0.0.0.0/0"
  }

  expect_failures = [var.ssh_cidr]
}
