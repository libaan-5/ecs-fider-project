variable "private_subnet_1" {
  type = string
}

variable "private_subnet_2" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "rds_security_group_id" {
  type = string
}