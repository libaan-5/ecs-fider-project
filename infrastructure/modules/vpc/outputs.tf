output "private_subnet_1" {
  value = aws_subnet.private-1.id
}

output "private_subnet_2" {
  value = aws_subnet.private-2.id
}

output "target_group_arn" {
  value = aws_lb_target_group.tg.arn
}
