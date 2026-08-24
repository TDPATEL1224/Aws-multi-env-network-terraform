variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region to deploy into"
}

variable "instance_type" {
  default = {
    "prod"    = "t3.medium"
    "nonprod" = "t2.micro"
  }
  description = "Instance type per environment"
  type        = map(string)
}

variable "env" {
  default     = "nonprod"
  type        = string
  description = "Deployment environment name"
}

variable "prefix" {
  default     = "app"
  type        = string
  description = "Short name prefix used to namespace resources"
}

variable "admin_ip" {
  type        = string
  description = "Your admin IP allowed to SSH into the bastion, in CIDR form, e.g. 203.0.113.10/32. Set this in terraform.tfvars (gitignored) - never commit a real IP."
}

variable "project_name" {
  type        = string
  default     = "multi-env-network"
  description = "Name shown on the placeholder webserver page"
}

variable "key_name" {
  type        = string
  default     = "nonprod-key"
  description = "Name of the SSH key pair for nonprod instances"
}

variable "default_tags" {
  type = map(any)
  default = {
    "Project" = "multi-env-network"
  }
}
