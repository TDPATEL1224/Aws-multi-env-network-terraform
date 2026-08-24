# VPC Peering Connection: nonprod (requester) <-> prod (accepter)

resource "aws_vpc_peering_connection" "this" {
  vpc_id      = var.requester_vpc_id
  peer_vpc_id = var.accepter_vpc_id
  auto_accept = true

  tags = merge(var.default_tags, {
    Name = "nonprod-to-prod-peering"
  })
}

# Route in nonprod's private route table pointing to prod's CIDR
resource "aws_route" "requester_to_accepter" {
  route_table_id            = var.requester_route_table_id
  destination_cidr_block    = var.accepter_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}

# Route in nonprod's public route table (bastion's subnet), if one exists
resource "aws_route" "requester_public_to_accepter" {
  count                      = var.requester_public_route_table_id != null ? 1 : 0
  route_table_id             = var.requester_public_route_table_id
  destination_cidr_block     = var.accepter_cidr
  vpc_peering_connection_id  = aws_vpc_peering_connection.this.id
}

# Route in prod's route table pointing back to nonprod's CIDR
resource "aws_route" "accepter_to_requester" {
  route_table_id            = var.accepter_route_table_id
  destination_cidr_block    = var.requester_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}
