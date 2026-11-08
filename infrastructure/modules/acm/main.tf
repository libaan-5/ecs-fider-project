resource "aws_acm_certificate" "cert" {
  domain_name       = "app.libaanolow.co.uk"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}


resource "cloudflare_dns_record" "dns_record" {
  name = "app.libaanolow.co.uk"
  proxied = false
  ttl = 1
  type = "CNAME"
  zone_id = "86f0a3a3b136c5ca0cea679088a65599"
  content = var.dns_name
}