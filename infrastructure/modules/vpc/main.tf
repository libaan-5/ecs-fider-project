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

locals {
  availability_zones = {
    "eu-west-2a" = { private_cidr = "10.0.11.0/24", public_cidr = "10.0.1.0/24" }
    "eu-west-2b" = { private_cidr = "10.0.12.0/24", public_cidr = "10.0.2.0/24" }
  }
}

resource "aws_nat_gateway" "ngw" {
  for_each      = local.availability_zones
  allocation_id = aws_eip.eip[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = {
    Name = "nat-gw-${each.key}"
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.gw]
}

resource "aws_eip" "eip" {
  for_each = local.availability_zones
  domain   = "vpc"
}

# 2 Private Subnets + 2 Public Subnets in a for_each loop

resource "aws_subnet" "private" {
  for_each          = local.availability_zones
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.private_cidr
  availability_zone = each.key

  tags = {
    Name = "ecs-subnet-private-${each.key}"
  }
}

resource "aws_subnet" "public" {
  for_each          = local.availability_zones
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.public_cidr
  availability_zone = each.key

  tags = {
    Name = "ecs-subnet-public-${each.key}"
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
  subnets                    = [for subnet in aws_subnet.public : subnet.id]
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
  name                 = "fider-tg"
  port                 = 3000
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = aws_vpc.main.id
  deregistration_delay = 30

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

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301" # permanent redirect
    }
  }
}