variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "db_security_group_id" {
  type        = string
  description = "Existing RDS security group ID"
}