
output "db_endpoint" {
  value = aws_db_instance.this.address
}

output "db_port" {
  value = aws_db_instance.this.port
}

output "db_name" {
  value = aws_db_instance.this.db_name
}

output "db_identifier" {
  value = aws_db_instance.this.identifier
}

output "db_security_group_ids" {
  value = aws_db_instance.this.vpc_security_group_ids
}
