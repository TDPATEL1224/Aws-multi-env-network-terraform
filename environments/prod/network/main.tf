module "network" {
  source = "../../../modules/network"

  env                  = var.env
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  prefix               = var.prefix
  default_tags         = var.default_tags
  create_nat_gateway   = false
}
