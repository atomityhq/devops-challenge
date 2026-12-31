resource "aws_vpc" "intern-vpc" {
  cidr_block = "10.42.0.0/16"

}

resource "aws_internet_gateway" "intern-ig" {
   vpc_id = aws_vpc.intern-vpc.id

   tags = {
     Name = "Intern task Internet Gateway"
   }
}

resource "aws_subnet" "public-subnet-intern-task" {
  vpc_id = aws_vpc.intern-vpc.id
  cidr_block = var.public-subnet-cidr-block
  map_public_ip_on_launch = true
  
  tags = {
    Name = "public-subnet-intern-task"
  }
}

resource "aws_route_table" "intern-task-rt" {
  vpc_id = aws_vpc.intern-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.intern-ig.id
  }

  tags = {
    Name = "Intern-public-Route-Table"
  }
}

resource "aws_route_table_association" "subnet-rt-association" {
  subnet_id = aws_subnet.public-subnet-intern-task.id
  route_table_id = aws_route_table.intern-task-rt.id
}

resource "aws_instance" "intern-task-app" {
  ami           = var.ami
  instance_type = var.instance_type
  subnet_id = aws_subnet.public-subnet-intern-task.id
  associate_public_ip_address = true
  vpc_security_group_ids = [ aws_security_group.intern-task-sg.id ]
  user_data    = file("${path.module}/user_data.sh")
  tags = {
    Environment = var.environment
    Name = "intern-task-app"
  }

  lifecycle {
    ignore_changes = [ user_data ]
  }

  depends_on = [ aws_route_table_association.subnet-rt-association,
                aws_vpc_security_group_egress_rule.egress_rule,
                aws_vpc_security_group_egress_rule.egress_rule_tls ]
}

resource "aws_security_group" "intern-task-sg" {
  name        = "intern-task-sg"
  description = "Allow restricted inbound traffic and HTTP/HTTPS outbound traffic"
  vpc_id      = aws_vpc.intern-vpc.id

  tags = {
    Name = "intern-task-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ingress_rule_app" {
  security_group_id = aws_security_group.intern-task-sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 5000
  ip_protocol = "tcp"
  to_port     = 5000

  tags = {
    Name = "app-ingress-rule"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ingress_rule_app_tls" {
  security_group_id = aws_security_group.intern-task-sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 5000
  ip_protocol = "tcp"
  to_port     = 5000

  tags = {
    Name = "app-ingress-rule-tls"
  }
}


resource "aws_vpc_security_group_ingress_rule" "ingress_rule" {
  security_group_id = aws_security_group.intern-task-sg.id
  cidr_ipv4   = var.ssh-subnet-cidr-block
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22

  tags = {
    Name = "ssh-ingress-rule"
  }
}

resource "aws_vpc_security_group_egress_rule" "egress_rule" {
  security_group_id = aws_security_group.intern-task-sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80
}
resource "aws_vpc_security_group_egress_rule" "egress_rule_tls" {
  security_group_id = aws_security_group.intern-task-sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443

  tags = {
    Name = "Allow_tls_outbound"
  }
}