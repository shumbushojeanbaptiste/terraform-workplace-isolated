locals {
  environments = {
    default = {
      instance_count = 3
      instance_type  = "t3.micro"
      environment    = "existing"
    }

    development = {
      instance_count = 1
      instance_type  = "t3.micro"
      environment    = "development"
    }

    staging = {
      instance_count = 2
      instance_type  = "t3.micro"
      environment    = "staging"
    }

    production = {
      instance_count = 3
      instance_type  = "t3.micro"
      environment    = "production"
    }
  }

  current_environment = local.environments[terraform.workspace]
}