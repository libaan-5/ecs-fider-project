resource "cloudflare_dns_record" "dns_record" {
  name    = "app.libaanolow.co.uk"
  proxied = false
  ttl     = 1
  type    = "CNAME"
  zone_id = data.cloudflare_zone.zone.id
  content = var.dns_name
}

data "cloudflare_zone" "zone" {
  filter = {
    name = "libaanolow.co.uk"
  }
}