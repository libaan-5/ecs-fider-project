variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "endpoint" {
  type = string
}

variable "db_password" {
  type = string
  sensitive = true
}

variable "repository_url" {
  type = string
}

variable "target_group_arn" {
  type = string
}