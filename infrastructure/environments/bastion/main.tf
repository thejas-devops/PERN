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

data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "mern-terraform-state-968267516716-ap-south-1"
    key    = "mern/shared-network/terraform.tfstate"
    region = "ap-south-1"
  }
}

data "terraform_remote_state" "security" {
  backend = "s3"

  config = {
    bucket = "mern-terraform-state-968267516716-ap-south-1"
    key    = "mern/security/terraform.tfstate"
    region = "ap-south-1"
  }
}

module "bastion" {
  source = "../../modules/bastion"

  project_name = "mern"
  instance_type = "t3.micro"

  public_subnet_id = data.terraform_remote_state.network.outputs.public_subnet_ids[0]

  security_group_id = data.terraform_remote_state.security.outputs.bastion_security_group_id
}