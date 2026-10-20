resource "aws_db_instance" "default" {
  allocated_storage    = 10
  db_name              = "fider"
  engine               = "postgres"
  engine_version       = "18.3"
  instance_class       = "db.t3.micro"
  username             = "fider"
  password             = var.db_password
  parameter_group_name = "postgres18"
  db_subnet_group_name = aws_db_subnet_group.rds.name

  skip_final_snapshot  = true
  publicly_accessible = false
}

resource "aws_db_subnet_group" "rds" {
  name = "fider-db-subnet-group"

  subnet_ids = [var.private_subnet_1, var.private_subnet_2]
}