mock_provider "aws" {}

variables {
  ssh_cidr = "203.0.113.10/32"
}

run "initial_infrastructure" {
  command = apply

  assert {
    condition     = aws_instance.app.user_data_replace_on_change == false
    error_message = "User data changes must not force instance replacement."
  }

  assert {
    condition     = aws_subnet.public.map_public_ip_on_launch
    error_message = "The public subnet must assign public IP addresses."
  }

  assert {
    condition     = output.app_port == 5000
    error_message = "The application must expose port 5000."
  }
}

run "unrelated_configuration_change" {
  command = plan

  variables {
    ssh_cidr = "198.51.100.20/32"
  }

  assert {
    condition     = aws_instance.app.id == run.initial_infrastructure.id
    error_message = "An unrelated SSH CIDR change must not replace the EC2 instance."
  }
}