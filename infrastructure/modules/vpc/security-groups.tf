# ALB SG

resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "The security group for the Application Load Balancer (ALB)."
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "example" {
  security_group_id = aws_security_group.alb.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  ip_protocol = "https"
  to_port     = 443
}

# RDS SG

resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "The security group for the RDS database."
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "example" {
  security_group_id = aws_security_group.rds.id

  cidr_ipv4   = "10.0.0.0/8"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80
}

# ECS TASK SG

resource "aws_security_group" "ecs-task" {
  name        = "ecs-task-sg"
  description = "The security group for the ECS tasks."
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "example" {
  security_group_id = aws_security_group.ecs-task.id

  cidr_ipv4   = "10.0.0.0/8"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80
}