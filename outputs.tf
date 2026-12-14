
output "configuration_files" {
  description = "Configuration file for each environment"

  value = {
    for environment, module_instance in module.parking_app_config :
    environment => module_instance.configuration_file
  }
}

output "application_ports" {
  description = "Application port for each environment"

  value = {
    for environment, module_instance in module.parking_app_config :
    environment => module_instance.application_port
  }
}

output "development_config_content" {
  description = "Content read from the development configuration file"

  value = data.local_file.development_config.content
}


output "development_tags" {
  value = local.development_tags
}

output "staging_tags" {
  value = local.staging_tags
}

output "production_tags" {
  value = local.production_tags
}

output "lookup_example" {
  value = local.staging_port
}

output "try_example" {
  value = local.testing_port
}
output "generated_app_config" {
  value = local.generated_app_config
}



output "network_vpc_id" {
  description = "VPC ID managed by this project"
  value       = aws_vpc.parking.id
}

output "network_vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.parking.cidr_block
}

output "network_subnet_id" {
  description = "Subnet ID managed by this project"
  value       = aws_subnet.parking.id
}

output "network_subnet_cidr" {
  description = "Subnet CIDR block"
  value       = aws_subnet.parking.cidr_block
}

output "parking_ec2_instance_ids" {
  description = "EC2 instance IDs managed by this project"
  value       = aws_instance.parking_api[*].id
}

