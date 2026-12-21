mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "initial" {
  command = apply

  assert {
    condition     = aws_instance.app.associate_public_ip_address && aws_route_table.public.route != null
    error_message = "The instance must have a public IP and a public route."
  }
  assert {
    condition     = output.app_port == 5000 && length(aws_security_group.app.ingress) == 2
    error_message = "Expose only the app and restricted SSH at the security group."
  }
  assert {
    condition     = strcontains(aws_instance.app.user_data, filebase64("../../intern-task-app/Dockerfile")) && strcontains(aws_instance.app.user_data, filebase64("../../intern-task-app/app/app.py"))
    error_message = "Bootstrap must embed the actual Dockerfile and application."
  }
}

run "unrelated_tag_change" {
  command = plan
  variables {
    tags = { Environment = "verification" }
  }
  assert {
    condition     = output.public_ip == run.initial.public_ip
    error_message = "An unrelated tag change must preserve the existing instance address."
  }
  assert {
    condition     = aws_instance.app.tags["Environment"] == "verification"
    error_message = "The unrelated change must actually be present in the plan."
  }
}

run "reject_worldwide_ssh" {
  command = plan
  variables {
    ssh_cidr = "0.0.0.0/0"
  }
  expect_failures = [var.ssh_cidr]
}

run "reject_invalid_ssh" {
  command = plan
  variables {
    ssh_cidr = "not-a-cidr"
  }
  expect_failures = [var.ssh_cidr]
}
