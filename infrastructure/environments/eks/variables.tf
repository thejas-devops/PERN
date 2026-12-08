
variable "project_name" {
  description = "Project name"
  type        = string
  default     = "mern"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "mern-eks-dev"
}

variable "instance_types" {
  description = "Worker node EC2 instance types"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "desired_size" {
  type    = number
  default = 2
}

variable "min_size" {
  type    = number
  default = 1
}

variable "max_size" {
  type    = number
  default = 3
}

variable "disk_size" {
  type    = number
  default = 30
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Allowed public IP addresses for EKS API access"
  type        = list(string)
  default     = ["13.232.9.91/32"]
}
