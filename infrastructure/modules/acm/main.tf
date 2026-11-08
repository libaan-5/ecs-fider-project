resource "aws_acm_certificate" "cert" {
  domain_name       = "app.libaanolow.co.uk"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}