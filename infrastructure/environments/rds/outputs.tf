
output "rds_endpoint" {
  value = module.rds.db_endpoint
}

output "rds_port" {
  value = module.rds.db_port
}

output "rds_database_name" {
  value = module.rds.db_name
}

output "rds_identifier" {
  value = module.rds.db_identifier
}

output "rds_master_secret_arn" {
  value     = module.rds.master_user_secret_arn
  sensitive = true
}
