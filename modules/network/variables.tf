variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region to deploy into"
}

variable "default_tags" {
  type        = map(any)
  default     = {}
  description = "Default tags applied to every resource this module creates"
}

variable "prefix" {
  type        = string
  description = "Short name prefix used to namespace resources (e.g. project or team name)"
}

variable "env" {
  type        = string
  default     = "dev"
  description = "Deployment environment name, e.g. nonprod / prod"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  default     = []
  description = "Public subnet CIDRs. Leave empty for a private-only VPC (e.g. prod)."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs"
}

variable "create_nat_gateway" {
  type        = bool
  default     = false
  description = "Whether to create a NAT Gateway so private subnets get outbound internet access"
}
