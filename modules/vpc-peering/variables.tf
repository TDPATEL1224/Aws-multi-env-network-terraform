variable "requester_vpc_id" {
  type        = string
  description = "VPC ID initiating the peering request (nonprod)"
}

variable "accepter_vpc_id" {
  type        = string
  description = "VPC ID accepting the peering request (prod)"
}

variable "requester_route_table_id" {
  type        = string
  description = "Private route table in the requester VPC (nonprod) to add the peering route to"
}

variable "requester_public_route_table_id" {
  type        = string
  default     = null
  description = "Public route table in the requester VPC (nonprod), if it has one - bastion lives here"
}

variable "accepter_route_table_id" {
  type        = string
  description = "Route table in the accepter VPC (prod) to add the peering route to"
}

variable "requester_cidr" {
  type        = string
  description = "CIDR block of the requester VPC (nonprod)"
}

variable "accepter_cidr" {
  type        = string
  description = "CIDR block of the accepter VPC (prod)"
}

variable "default_tags" {
  type    = map(any)
  default = {}
}
