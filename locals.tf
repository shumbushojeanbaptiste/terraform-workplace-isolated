
locals {
  application_ports = {
    development = 8000
    staging     = 8001
    production  = 8002
  }

  default_tags = {
    Project   = "Parking Management"
    ManagedBy = "Terraform"
  }

  environment_tags = {
    development = {
      Environment = "development"
      CostCenter  = "DEV"
    }

    staging = {
      Environment = "staging"
      CostCenter  = "STG"
    }

    production = {
      Environment = "production"
      CostCenter  = "PROD"
    }
  }

  development_tags = merge(
    local.default_tags,
    local.environment_tags["development"]
  )

  staging_tags = merge(
    local.default_tags,
    local.environment_tags["staging"]
  )

  production_tags = merge(
    local.default_tags,
    local.environment_tags["production"]
  )

  staging_port = lookup(
    local.application_ports,
    "staging",
    8080
  )

  testing_port = try(
    local.application_ports["testing"],
    8080
  )


}


locals {
  generated_app_config = templatefile(
    "${path.module}/templates/app-config.tftpl",
    {
      application_name = "parking-api"
      environment      = "development"
      application_port = 8000
      database_host    = "localhost"
    }
  )
}
