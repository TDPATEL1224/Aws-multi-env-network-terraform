provider "aws" {
  region = "us-east-1"
}

data "terraform_remote_state" "nonprod" {
  backend = "s3"
  config = {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "nonprod-network/terraform.tfstate"
    region = "us-east-1"
  }
}

data "terraform_remote_state" "prod" {
  backend = "s3"
  config = {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "prod-network/terraform.tfstate"
    region = "us-east-1"
  }
}

module "peering" {
  source = "../../modules/vpc-peering"

  requester_vpc_id                = data.terraform_remote_state.nonprod.outputs.vpc_id
  accepter_vpc_id                 = data.terraform_remote_state.prod.outputs.vpc_id
  requester_route_table_id        = data.terraform_remote_state.nonprod.outputs.private_route_table_id
  requester_public_route_table_id = data.terraform_remote_state.nonprod.outputs.public_route_table_id
  accepter_route_table_id         = data.terraform_remote_state.prod.outputs.private_route_table_id
  requester_cidr                  = "10.1.0.0/16"
  accepter_cidr                   = "10.100.0.0/16"

  default_tags = {
    Project = "multi-env-network"
  }
}
