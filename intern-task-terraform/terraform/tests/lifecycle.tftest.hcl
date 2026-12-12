mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "bootstrap" {
  command = apply

  assert {
    condition     = output.app_port == 5000
    error_message = "Application port must match Task 1."
  }
}

run "change_instance_name" {
  command = plan

  variables {
    instance_name = "intern-task-app-renamed"
  }

  assert {
    condition     = output.public_ip == run.bootstrap.public_ip
    error_message = "Changing the name should preserve the existing instance."
  }
}
