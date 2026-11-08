variable "db_password" {
  type      = string
  sensitive = true
}

variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "validation_dns_record" {
  type = any
}

variable "acm_certificate_arn" {
  type = string
}