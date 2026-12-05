variable "project_name" {
  type    = string
  default = "mern"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "public_subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}