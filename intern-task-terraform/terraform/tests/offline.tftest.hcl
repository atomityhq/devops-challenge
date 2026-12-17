mock_provider "aws" {
  mock_resource "aws_instance" {
    defaults = { public_ip = "192.0.2.20" }
  }
}

variables {
  ssh_cidr = "192.0.2.14/32"
}

run "initial_mock_apply" {
  command = apply

  assert {
    condition     = output.app_port == 5000 && output.public_ip == "192.0.2.20"
    error_message = "Expected the actual app port and the EC2 public IP output."
  }

  assert {
    condition = (
      aws_subnet.public.map_public_ip_on_launch && aws_instance.app.associate_public_ip_address &&
      aws_route_table_association.public.route_table_id == aws_route_table.public.id &&
      anytrue([for route in aws_route_table.public.route : route.cidr_block == "0.0.0.0/0" && route.gateway_id == aws_internet_gateway.app.id])
    )
    error_message = "Expected a public IP and a route from the subnet through the Internet Gateway."
  }

  assert {
    condition = (
      length(aws_security_group.app.ingress) == 2 &&
      anytrue([for rule in aws_security_group.app.ingress : rule.from_port == 22 && rule.to_port == 22 && rule.protocol == "tcp" && try(one(rule.cidr_blocks), "") == var.ssh_cidr]) &&
      anytrue([for rule in aws_security_group.app.ingress : rule.from_port == output.app_port && rule.to_port == output.app_port && rule.protocol == "tcp" && try(one(rule.cidr_blocks), "") == "0.0.0.0/0"])
    )
    error_message = "Expected only restricted SSH and public HTTP at the AWS edge."
  }

  assert {
    condition     = strcontains(aws_instance.app.user_data, filebase64("${path.module}/../../intern-task-app/Dockerfile")) && strcontains(aws_instance.app.user_data, filebase64("${path.module}/../../intern-task-app/app/app.py"))
    error_message = "The bootstrap must embed the challenge app and its Dockerfile."
  }
}

run "tag_change_plan" {
  command = plan

  variables {
    tags = { Environment = "test" }
  }

  assert {
    condition     = aws_instance.app.tags["Environment"] == "test"
    error_message = "The instance should pick up the optional tag."
  }
}

run "reject_world_open_ssh" {
  command = plan

  variables {
    ssh_cidr = "0.0.0.0/0"
  }

  expect_failures = [var.ssh_cidr]
  }
