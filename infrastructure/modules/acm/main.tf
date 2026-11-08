data "aws_acm_certificate" "issued" {
  domain   = "app.libaanolow.co.uk"
  statuses = ["ISSUED"]
}

resource "cloudflare_dns_record" "dns_record" {
  name = "app.libaanolow.co.uk"
  ttl = 1
  type = "CNAME"
  zone_id = "86f0a3a3b136c5ca0cea679088a65599"
  content = var.dns_name
}