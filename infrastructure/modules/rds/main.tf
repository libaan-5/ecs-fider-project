resource "aws_db_instance" "default" {
  allocated_storage               = 10
  db_name                         = "fider"
  engine                          = "postgres"
  engine_version                  = "18.3"
  instance_class                  = "db.t3.micro"
  username                        = "fider"
  password                        = var.db_password
  db_subnet_group_name            = aws_db_subnet_group.rds.name
  vpc_security_group_ids          = [var.rds_security_group_id]
  enabled_cloudwatch_logs_exports = ["postgresql"]

  skip_final_snapshot = true
  publicly_accessible = false
}

resource "aws_db_subnet_group" "rds" {
  name = "fider-db-subnet-group"

  subnet_ids = [var.private_subnet_1, var.private_subnet_2]
}