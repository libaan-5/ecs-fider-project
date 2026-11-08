resource "cloudflare_dns_record" "validation" {
  for_each = {
    for dvo in var.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      value = dvo.resource_record_value
      type  = dvo.resource_record_type
    }
  }

  zone_id = var.zone_id
  ttl     = 1
  name    = each.value.name
  type    = each.value.type
  content = each.value.value

}
