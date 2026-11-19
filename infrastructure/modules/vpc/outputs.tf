output "private_subnet" {
  value = [for subnet in aws_subnet.private : subnet.id]
}

output "target_group_arn" {
  value = aws_lb_target_group.tg.arn
}

output "ecs_security_group_id" {
  value = aws_security_group.ecs-task.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}

output "dns_name" {
  value = aws_lb.alb.dns_name
}