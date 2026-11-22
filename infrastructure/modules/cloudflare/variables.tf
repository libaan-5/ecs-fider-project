variable "dns_name" {
  type = string
}

variable "dkim_tokens" {
  type = list(string)
}

variable "domain" {
  type = string
}

variable "verification_token" {
  type = string
}