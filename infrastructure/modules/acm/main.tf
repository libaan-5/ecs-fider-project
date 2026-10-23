data "aws_acm_certificate" "issued" {
  domain   = "app.libaanolow.co.uk"
  statuses = ["ISSUED"]
}