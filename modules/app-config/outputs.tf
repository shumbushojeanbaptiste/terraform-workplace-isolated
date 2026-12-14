output "application_name" {
  value = var.application_name
}

output "environment" {
  value = var.environment
}

output "configuration_file" {
  value = local_file.application_config.filename
}
output "application_port" {
  value = var.application_port
}