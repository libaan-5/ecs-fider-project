output "repository_url" {
  value = module.ecr.repository_url
}

output "acm_certificate_arn" {
  value = aws_acm_certificate_validation.validation.certificate_arn
}

# output "github_actions_role_arn" {
#   value = module.github-oidc.github_actions_role_arn
# }