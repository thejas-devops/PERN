terraform {
  backend "s3" {
    bucket       = "mern-terraform-state-968267516716-ap-south-1"
    key          = "mern/rds/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}