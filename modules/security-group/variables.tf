variable "name" {
  type        = string
  description = "Security group name"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID this security group belongs to"
}

variable "ingress_rules" {
  description = "List of ingress rules to attach to the security group"
  type = list(object({
    description     = string
    from_port       = number
    to_port         = number
    protocol        = string
    cidr_blocks     = optional(list(string), [])
    security_groups = optional(list(string), [])
  }))
}

variable "tags" {
  type    = map(any)
  default = {}
}
