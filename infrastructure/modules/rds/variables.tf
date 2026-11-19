variable "private_subnet" {
  type = list(string)
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "rds_security_group_id" {
  type = string
}