output "current_workspace" {
  value = terraform.workspace
}

output "current_environment" {
  value = local.current_environment.environment
}

output "planned_instance_count" {
  value = local.current_environment.instance_count
}

output "planned_instance_type" {
  value = local.current_environment.instance_type
}