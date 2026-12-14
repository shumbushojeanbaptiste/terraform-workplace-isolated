
data "local_file" "development_config" {
  filename = module.parking_app_config["development"].configuration_file
}

