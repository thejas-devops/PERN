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

variable "eks_application_security_group_id" {
  description = "EKS application security group allowed to access PostgreSQL"
  type        = string
  default     = null
}