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

variable "oauth_github_secret" {
  type      = string
  sensitive = true
}

variable "oauth_github_clientid" {
  type      = string
  sensitive = true
}

variable "image_tag" {
  type    = string
  default = "latest"
}