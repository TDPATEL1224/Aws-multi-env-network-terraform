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

variable "default_tags" {
  default = {
    "Project" = "multi-env-network"
  }
  type        = map(any)
  description = "Default tags applied to all AWS resources"
}

variable "prefix" {
  default     = "app"
  type        = string
  description = "Short name prefix used to namespace resources"
}

variable "env" {
  default     = "prod"
  type        = string
  description = "Deployment environment name"
}

variable "key_name" {
  type        = string
  default     = "prod-key"
  description = "Name of the SSH key pair for prod instances (kept separate from the nonprod key)"
}
