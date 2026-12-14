
locals {
  app_config_environments = {
    development = {
      application_port = 8000
    }

    staging = {
      application_port = 8001
    }

    production = {
      application_port = 8002
    }
  }
}

module "parking_app_config" {
  for_each = local.app_config_environments

  source = "./modules/app-config"

  application_name = "parking-api"
  environment      = each.key
  application_port = each.value.application_port
}

resource "aws_vpc" "parking" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "parking-api-vpc"
  }
}

resource "aws_subnet" "parking" {
  vpc_id                  = aws_vpc.parking.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "parking-api-subnet"
  }
}

resource "aws_instance" "parking_api" {
  count = 3

  ami           = var.parking_api_ami
  instance_type = var.parking_api_instance_type
  subnet_id     = aws_subnet.parking.id

  tags = {
    Name = "parking-api-${count.index + 1}"
  }
}

moved {
  from = module.parking_app_config
  to   = module.parking_app_config["development"]
}

