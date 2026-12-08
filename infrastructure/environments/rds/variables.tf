variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "db_security_group_id" {
  type    = string
  default = "sg-0952ecf6663cffadd"
}

variable "eks_application_security_group_id" {
  type    = string
  default = null
}

