provider "aws" {
  region = var.aws_region
}

# Read the nonprod network state produced by ../network
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "nonprod-network/terraform.tfstate"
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
  name_prefix = "${var.prefix}-${var.env}"
}

# ---------- Security groups ----------

module "bastion_sg" {
  source = "../../../modules/security-group"
  name   = "${local.name_prefix}-bastion-sg"
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id
  ingress_rules = [
    {
      description = "SSH from admin"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.admin_ip]
    }
  ]
  tags = var.default_tags
}

module "web_sg" {
  source = "../../../modules/security-group"
  name   = "${local.name_prefix}-web-sg"
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id
  ingress_rules = [
    {
      description     = "SSH from bastion"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [module.bastion_sg.sg_id]
    },
    {
      description     = "HTTP from bastion"
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = [module.bastion_sg.sg_id]
    }
  ]
  tags = var.default_tags
}

# ---------- Bastion host (public subnet) ----------

resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.latest_amazon_linux.id
  instance_type               = lookup(var.instance_type, var.env, "t2.micro")
  subnet_id                   = data.terraform_remote_state.network.outputs.public_subnet_ids[0]
  key_name                    = var.key_name
  vpc_security_group_ids      = [module.bastion_sg.sg_id]
  associate_public_ip_address = true

  tags = merge(var.default_tags, {
    Name = "${local.name_prefix}-bastion"
  })
}

# ---------- Web servers (private subnets, Apache installed via user_data) ----------

resource "aws_instance" "webserver" {
  for_each = { vm1 = 0, vm2 = 1 }

  ami                         = data.aws_ami.latest_amazon_linux.id
  instance_type               = lookup(var.instance_type, var.env, "t2.micro")
  subnet_id                   = data.terraform_remote_state.network.outputs.private_subnet_ids[each.value]
  key_name                    = var.key_name
  vpc_security_group_ids      = [module.web_sg.sg_id]
  associate_public_ip_address = false

  user_data = templatefile("${path.module}/install_httpd.sh.tpl", {
    project_name = var.project_name
    env          = var.env
  })

  tags = merge(var.default_tags, {
    Name = "${local.name_prefix}-${each.key}"
  })
}
