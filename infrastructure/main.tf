module "acm" {
  source = "./modules/acm"
}

module "cloudflare" {
  source = "./modules/cloudflare"

  dns_name           = module.vpc.dns_name
  dkim_tokens        = module.ses.dkim_tokens
  domain             = module.ses.domain
  verification_token = module.ses.verification_token
}

module "cert_validation" {
  source = "./modules/cert_validation"

  domain_validation_options = module.acm.domain_validation_options
}

module "ecr" {
  source = "./modules/ecr"
}

module "ecs" {
  source = "./modules/ecs"

  jwt_secret            = var.jwt_secret
  endpoint              = module.rds.endpoint
  db_password           = var.db_password
  repository_url        = module.ecr.repository_url
  target_group_arn      = module.vpc.target_group_arn
  private_subnet        = module.vpc.private_subnet
  ecs_security_group_id = module.vpc.ecs_security_group_id
  smtp_user             = var.smtp_user
  smtp_pass             = var.smtp_pass
  oauth_google_secret   = var.oauth_google_secret
  oauth_google_clientid = var.oauth_google_clientid
  oauth_github_secret   = var.oauth_github_secret
  oauth_github_clientid = var.oauth_github_clientid
  image_tag             = var.image_tag
}

module "rds" {
  source = "./modules/rds"

  private_subnet        = module.vpc.private_subnet
  db_password           = var.db_password
  rds_security_group_id = module.vpc.rds_security_group_id

}

module "vpc" {
  source = "./modules/vpc"

  acm_certificate_arn = aws_acm_certificate_validation.validation.certificate_arn
}

module "ses" {
  source = "./modules/ses"
}


resource "aws_acm_certificate_validation" "validation" {
  certificate_arn         = module.acm.certificate_arn
  validation_record_fqdns = [for record in module.cert_validation.validation_dns_record : record.name]
}

