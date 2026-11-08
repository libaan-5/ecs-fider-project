resource "aws_acm_certificate" "cert" {
  domain_name       = "app.libaanolow.co.uk"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "validation" {
  certificate_arn         = aws_acm_certificate.cert.arn
  validation_record_fqdns = [for record in var.validation_dns_record : record.fqdn]
}