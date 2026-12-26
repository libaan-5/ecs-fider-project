# ALB SG

resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "The security group for the Application Load Balancer (ALB)."
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "alb-ingress" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80
}

resource "aws_vpc_security_group_egress_rule" "alb-egress-to-ecs" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.ecs-task.id

  from_port   = 3000
  ip_protocol = "tcp"
  to_port     = 3000
}

# RDS SG

resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "The security group for the RDS database."
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "rds-ingress" {
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = aws_security_group.ecs-task.id

  from_port   = 5432
  ip_protocol = "tcp"
  to_port     = 5432
}

# ECS TASK SG

resource "aws_security_group" "ecs-task" {
  name        = "ecs-task-sg"
  description = "The security group for the ECS tasks."
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "ecs-ingress" {
  security_group_id            = aws_security_group.ecs-task.id
  referenced_security_group_id = aws_security_group.alb.id

  from_port   = 3000
  ip_protocol = "tcp"
  to_port     = 3000
}

resource "aws_vpc_security_group_egress_rule" "ecs-egress-to-rds" {
  security_group_id            = aws_security_group.ecs-task.id
  referenced_security_group_id = aws_security_group.rds.id

  from_port   = 5432
  ip_protocol = "tcp"
  to_port     = 5432
}

resource "aws_vpc_security_group_egress_rule" "ecs-egress-to-https" {
  security_group_id = aws_security_group.ecs-task.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  ip_protocol = "tcp"
  to_port     = 443
}

resource "aws_vpc_security_group_egress_rule" "ecs-egress-to-smtp" {
  security_group_id = aws_security_group.ecs-task.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 587
  ip_protocol = "tcp"
  to_port     = 587
}