
variable "project_name" {
  type    = string
  default = "mern"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "engine_version" {
  type    = string
  default = "16.4"
}

variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "database_name" {
  type    = string
  default = "shackpulse"
}

variable "database_username" {
  type    = string
  default = "shackpulse_admin"
}

variable "private_db_subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "deletion_protection" {
  type    = bool
  default = true
}
