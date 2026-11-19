# Create route table for private subnets

resource "aws_route_table" "rt_private_subnet" {
  for_each = local.availability_zones
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw[each.key].id
  }
}

# Create route table for public subnets

resource "aws_route_table" "rt_public_subnet" {
  for_each = local.availability_zones
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
}

# Public route table association

resource "aws_route_table_association" "public" {
  for_each = local.availability_zones
  subnet_id      = [for subnet in aws_subnet.public : subnet.id]
  route_table_id = aws_route_table.rt_public_subnet[each.key].id
}

# Private route table association

resource "aws_route_table_association" "private" {
  for_each = local.availability_zones
  subnet_id      = [for subnet in aws_subnet.private : subnet.id]
  route_table_id = aws_route_table.rt_private_subnet[each.key].id
}
