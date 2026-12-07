
mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "baseline" {
  command = apply

  assert {
    condition     = output.app_port == 5000
    error_message = "The application must listen on port 5000."
  }
}

run "change_ssh_cidr" {
  command = plan

  variables {
    ssh_cidr = "203.0.113.20/32"
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.ssh.cidr_ipv4 == "203.0.113.20/32"
    error_message = "The SSH CIDR was not updated correctly."
  }

  assert {
    condition     = output.app_port == 5000
    error_message = "The application port must remain unchanged."
  }
}
