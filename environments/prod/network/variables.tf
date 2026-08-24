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
  default     = "10.100.0.0/16"
  type        = string
  description = "Prod VPC CIDR"
}

variable "private_subnet_cidrs" {
  default     = ["10.100.3.0/24", "10.100.4.0/24"]
  type        = list(string)
  description = "Private subnet CIDRs for the prod VMs"
}

variable "env" {
  default     = "prod"
  type        = string
  description = "Deployment environment name"
}
