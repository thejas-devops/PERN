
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

  project_name      = "mern"
  environment       = var.environment
  engine_version    = "16.16"
  instance_class    = "db.t3.micro"
  database_name     = "shackpulse"
  database_username = "shackpulse_admin"

  private_db_subnet_ids = data.terraform_remote_state.network.outputs.private_db_subnets

  security_group_ids = [
    var.db_security_group_id
  ]

  multi_az            = false
  deletion_protection = true
}

resource "aws_vpc_security_group_ingress_rule" "postgres_from_eks" {
  count = var.eks_application_security_group_id == null ? 0 : 1

  security_group_id            = var.db_security_group_id
  referenced_security_group_id = var.eks_application_security_group_id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "PostgreSQL access from EKS application workloads"
}
