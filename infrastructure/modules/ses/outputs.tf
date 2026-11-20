output "dkim_tokens" {
  value = aws_ses_domain_dkim.dkim.dkim_tokens
}

output "domain" {
  value = aws_ses_domain_identity.domain_identity.domain
}