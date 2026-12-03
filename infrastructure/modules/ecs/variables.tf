variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "endpoint" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "repository_url" {
  type = string
}

variable "target_group_arn" {
  type = string
}

variable "private_subnet" {
  type = list(string)
}

variable "ecs_security_group_id" {
  type = string
}

variable "smtp_user" {
  type      = string
  sensitive = true
}

variable "smtp_pass" {
  type      = string
  sensitive = true
}

variable "oauth_google_secret" {
  type      = string
  sensitive = true
}

variable "oauth_google_clientid" {
  type      = string
  sensitive = true
}

variable "oauth_github_clientid" {
  type      = string
  sensitive = true
}

variable "oauth_github_secret" {
  type      = string
  sensitive = true
}

variable "image_tag" {
  type = string
}

