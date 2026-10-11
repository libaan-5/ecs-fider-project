resource "aws_db_instance" "default" {
  allocated_storage    = 10
  db_name              = "mydb"
  engine               = "postgres"
  engine_version       = "18"
  instance_class       = "db.t3.micro"
  username             = "fider"
  password             = "fider"
  parameter_group_name = "postgres18"
  skip_final_snapshot  = true
}
