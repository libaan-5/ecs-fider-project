# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

   tags = {
    Name = "ecs-project"
  }
}

# Create an Internet Gateway within the VPC

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main"
  }
}

# 2 availability zones (eu-west-2a and eu-west-2b)

data "aws_availability_zone" "az-1" {
  name = "eu-west-2a"
}

data "aws_availability_zone" "az-2" {
  name = "eu-west-2b"
}

# Create a NAT Gateway within the VPC

resource "aws_nat_gateway" "ngw" {
  allocation_id = aws_eip.one.id
  subnet_id     = aws_subnet.public-1.id

  tags = {
    Name = "NAT GW"
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.gw]
}

resource "aws_eip" "one" {
  instance = aws_nat_gateway.ngw.id
  domain   = "vpc"
}

# 2 Private Subnets

resource "aws_subnet" "private-1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.11.0/24"
  availability_zone = data.aws_availability_zone.az-1

  tags = {
    Name = "ecs-subnet-private-1"
  }
}

resource "aws_subnet" "private-2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.12.0/24"
  availability_zone = data.aws_availability_zone.az-2

  tags = {
    Name = "ecs-subnet-private-2"
  }
}

# 2 Public Subnets

resource "aws_subnet" "public-1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
  availability_zone = data.aws_availability_zone.az-1

  tags = {
    Name = "ecs-subnet-public-1"
  }
}

resource "aws_subnet" "public-2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
  availability_zone = data.aws_availability_zone.az-2

  tags = {
    Name = "ecs-subnet-public-2"
  }
}

# Route Table Association to subnets

# Public route table association

resource "aws_route_table_association" "public-1" {
  subnet_id      = aws_subnet.public-1.id
  route_table_id = aws_route_table.rt_public_subnet.id
}

resource "aws_route_table_association" "public-2" {
  subnet_id      = aws_subnet.public-2.id
  route_table_id = aws_route_table.rt_public_subnet.id
}

# Private route table association

resource "aws_route_table_association" "private-1" {
  subnet_id      = aws_subnet.private-1.id
  route_table_id = aws_route_table.rt_private_subnet.id
}

resource "aws_route_table_association" "private-2" {
  subnet_id      = aws_subnet.private-2.id
  route_table_id = aws_route_table.rt_private_subnet.id
}

