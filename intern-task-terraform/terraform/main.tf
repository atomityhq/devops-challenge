provider "aws" {
  region                      = var.region
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  default_tags {
    tags = { Environment = var.environment, ManagedBy = "terraform" }
  }
}

locals {
  name      = "intern-task-${var.environment}"
  app_dir   = "${path.module}/../../intern-task-app"
  app_port  = tonumber(regex("(?m)^EXPOSE\\s+(\\d+)", file("${local.app_dir}/Dockerfile"))[0])
  ssh_cidrs = toset([var.ssh_cidr])
}

module "vpc" {
  source = "./modules/vpc"

  name              = local.name
  vpc_cidr          = var.vpc_cidr
  subnet_cidr       = var.subnet_cidr
  availability_zone = "${var.region}a"
  app_port          = local.app_port
  ssh_cidrs         = local.ssh_cidrs
}

module "security_group" {
  source = "./modules/security_group"

  name      = local.name
  vpc_id    = module.vpc.vpc_id
  app_port  = local.app_port
  ssh_cidrs = local.ssh_cidrs
}

module "ec2" {
  source = "./modules/ec2"

  name              = local.name
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  subnet_id         = module.vpc.subnet_id
  security_group_id = module.security_group.id
  app_port          = local.app_port
  ssh_cidrs         = local.ssh_cidrs
  ssh_public_key    = var.ssh_public_key
  dockerfile        = file("${local.app_dir}/Dockerfile")
  app_source        = file("${local.app_dir}/app/app.py")
}
