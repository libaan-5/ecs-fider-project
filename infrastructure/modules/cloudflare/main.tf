resource "cloudflare_dns_record" "dns_record" {
  name    = "app.libaanolow.co.uk"
  proxied = false
  ttl     = 1
  type    = "CNAME"
  zone_id = data.cloudflare_zone.zone.id
  content = var.dns_name
}

resource "cloudflare_dns_record" "validation" {
  for_each = {
    for dvo in var.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      value = dvo.resource_record_value
      type  = dvo.resource_record_type
    }
  }

  zone_id = data.cloudflare_zone.zone.id
  ttl     = 1
  name    = each.value.name
  type    = each.value.type
  content = each.value.value

}

data "cloudflare_zone" "zone" {
  filter = {
    name = "libaanolow.co.uk"
  }
}