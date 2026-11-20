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

resource "cloudflare_dns_record" "ses_dkim_record" {
  for_each = toset(var.dkim_tokens)

  zone_id = data.cloudflare_zone.zone.id
  name    = "${each.value}._domainkey"
  type    = "CNAME"
  content = "${each.value}.dkim.amazonses.com"
  ttl     = 3600
  proxied = false
}

resource "aws_ses_domain_identity_verification" "domain_verification" {
  domain = var.domain

  depends_on = [cloudflare_dns_record.ses_dkim_record]
}