variable "project_name" {
  type    = string
  default = "mern"
}

variable "repositories" {
  type = list(string)

  default = [
    "mern-backend",
    "mern-frontend"
  ]
}