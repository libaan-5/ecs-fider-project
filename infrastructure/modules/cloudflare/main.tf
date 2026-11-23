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

resource "cloudflare_dns_record" "ses_domain_verification" {
  name    = "_amazonses"
  proxied = false
  ttl     = 1
  type    = "TXT"
  zone_id = data.cloudflare_zone.zone.id
  content = var.verification_token
}


resource "cloudflare_dns_record" "ses_dkim_record" {
  for_each = {
    token1 = var.dkim_tokens[0]
    token2 = var.dkim_tokens[1]
    token3 = var.dkim_tokens[2]
  }

  zone_id = data.cloudflare_zone.zone.id
  name    = "${each.value}._domainkey"
  type    = "CNAME"
  content = "${each.value}.dkim.amazonses.com"
  ttl     = 3600
  proxied = false
}

resource "aws_ses_domain_identity_verification" "domain_verification" {
  domain = var.domain

  depends_on = [cloudflare_dns_record.ses_domain_verification]
}