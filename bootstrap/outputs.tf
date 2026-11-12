output "github_actions_role_arn" {
  value = aws_iam_role.githubOIDC_role.arn
}