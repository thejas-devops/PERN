data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "mern-terraform-state-968267516716-ap-south-1"
    key    = "mern/shared-network/terraform.tfstate"
    region = var.aws_region
  }
}

module "rds" {
  source = "../../modules/rds"

  project_name   = "mern"
  environment    = var.environment
  instance_class = "db.t3.micro"

  database_name = "shackpulse"

  private_db_subnet_ids = data.terraform_remote_state.network.outputs.private_db_subnets

  security_group_ids = [
    var.db_security_group_id
  ]

  multi_az           = false
  deletion_protection = true
}