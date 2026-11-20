resource "aws_ses_domain_identity" "domain_identity" {
  domain = "libaanolow.co.uk"
}

resource "aws_ses_domain_dkim" "dkim" {
  domain = aws_ses_domain_identity.domain_identity.domain
}