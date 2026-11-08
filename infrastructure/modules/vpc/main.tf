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
  domain = "vpc"
}

# 2 Private Subnets

resource "aws_subnet" "private-1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = data.aws_availability_zone.az-1.name

  tags = {
    Name = "ecs-subnet-private-1"
  }
}

resource "aws_subnet" "private-2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = data.aws_availability_zone.az-2.name

  tags = {
    Name = "ecs-subnet-private-2"
  }
}

# 2 Public Subnets

resource "aws_subnet" "public-1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = data.aws_availability_zone.az-1.name

  tags = {
    Name = "ecs-subnet-public-1"
  }
}

resource "aws_subnet" "public-2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zone.az-2.name

  tags = {
    Name = "ecs-subnet-public-2"
  }
}

# S3 for ALB

resource "aws_s3_bucket" "alb-logs" {
  bucket = "ecs-alb-access-logss-libaan-2026"

  force_destroy = true
}

# Create the Application Load Balancer

resource "aws_lb" "alb" {
  name                       = "ecs-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = [aws_subnet.public-1.id, aws_subnet.public-2.id]
  depends_on                 = [aws_s3_bucket_policy.allow_alb_bucket]
  enable_deletion_protection = false

  access_logs {
    bucket  = aws_s3_bucket.alb-logs.id
    prefix  = "alb-logs"
    enabled = true
  }

  tags = {
    Environment = "production"
  }
}

resource "aws_s3_bucket_policy" "allow_alb_bucket" {
  bucket = aws_s3_bucket.alb-logs.id
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "logdelivery.elasticloadbalancing.amazonaws.com"
        },
        "Action" : "s3:PutObject",
        "Resource" : "${aws_s3_bucket.alb-logs.arn}/alb-logs/AWSLogs/463256610751/*"
      }
    ]
  })
}

resource "aws_lb_target_group" "tg" {
  name        = "fider-tg"
  port        = 3000
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = aws_vpc.main.id

  health_check {
    path = "/_health"
  }
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}