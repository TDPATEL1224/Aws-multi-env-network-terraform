variable "default_tags" {
  default = {
    "Project" = "multi-env-network"
  }
  type        = map(any)
  description = "Default tags applied to all AWS resources"
}

variable "prefix" {
  type        = string
  default     = "app"
  description = "Short name prefix used to namespace resources"
}

variable "vpc_cidr" {
  default     = "10.1.0.0/16"
  type        = string
  description = "Nonprod VPC CIDR"
}

variable "public_subnet_cidrs" {
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
  type        = list(string)
  description = "Public subnet CIDRs for bastion/NAT"
}

variable "private_subnet_cidrs" {
  default     = ["10.1.3.0/24", "10.1.4.0/24"]
  type        = list(string)
  description = "Private subnet CIDRs for the application VMs"
}

variable "env" {
  default     = "nonprod"
  type        = string
  description = "Deployment environment name"
}
