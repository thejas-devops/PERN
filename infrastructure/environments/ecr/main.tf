terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

module "ecr" {
  source = "../../modules/ecr"

  project_name = "mern"

  repositories = [
    "mern-backend",
    "mern-frontend"
  ]
}