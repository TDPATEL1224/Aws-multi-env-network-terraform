provider "aws" {
  region = var.aws_region
}

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "prod-network/terraform.tfstate"
    region = "us-east-1"
  }
}

# Pull the nonprod bastion's security group ID from its state, so the
# prod SG can allow traffic from it over the VPC peering connection
# without hardcoding a security group ID anywhere.
data "terraform_remote_state" "nonprod_compute" {
  backend = "s3"
  config = {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "nonprod-compute/terraform.tfstate"
    region = "us-east-1"
  }
}

data "aws_ami" "latest_amazon_linux" {
  owners      = ["amazon"]
  most_recent = true
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

locals {
  name_prefix   = "${var.prefix}-${var.env}"
  bastion_sg_id = data.terraform_remote_state.nonprod_compute.outputs.bastion_sg_id
}

# ---------- Security groups ----------

module "prod_sg" {
  source = "../../../modules/security-group"
  name   = "${local.name_prefix}-sg"
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id
  ingress_rules = [
    {
      description     = "SSH from nonprod bastion via VPC peering"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [local.bastion_sg_id]
    }
  ]
  tags = var.default_tags
}

# Optional: database-tier security group, applied to vm2 only. Demonstrates
# per-instance security group assignment within a for_each resource block.
module "db_sg" {
  source = "../../../modules/security-group"
  name   = "${local.name_prefix}-vm2-db-sg"
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id
  ingress_rules = [
    {
      description     = "MySQL from nonprod bastion via VPC peering"
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = [local.bastion_sg_id]
    }
  ]
  tags = var.default_tags
}

# ---------- Prod VMs (private subnets, base AMI only) ----------

resource "aws_instance" "vm" {
  for_each = { vm1 = 0, vm2 = 1 }

  ami                          = data.aws_ami.latest_amazon_linux.id
  instance_type                = lookup(var.instance_type, var.env, "t3.medium")
  subnet_id                    = data.terraform_remote_state.network.outputs.private_subnet_ids[each.value]
  key_name                     = var.key_name
  associate_public_ip_address  = false

  vpc_security_group_ids = each.key == "vm2" ? [
    module.prod_sg.sg_id,
    module.db_sg.sg_id
  ] : [module.prod_sg.sg_id]

  tags = merge(var.default_tags, {
    Name = "${local.name_prefix}-${each.key}"
  })
}
