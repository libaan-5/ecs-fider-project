module "acm" {
  source = "./modules/acm"
}

module "cloudflare" {
  source = "./modules/cloudflare"

  dns_name = module.vpc.dns_name
}

module "cert_validation" {
  source = "./modules/cert_validation"

  domain_validation_options = module.acm.domain_validation_options
  zone_id                   = module.cloudflare.zone_id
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
  private_subnet_1      = module.vpc.private_subnet_1
  private_subnet_2      = module.vpc.private_subnet_2
  ecs_security_group_id = module.vpc.ecs_security_group_id
}

module "rds" {
  source = "./modules/rds"

  private_subnet_1      = module.vpc.private_subnet_1
  private_subnet_2      = module.vpc.private_subnet_2
  db_password           = var.db_password
  rds_security_group_id = module.vpc.rds_security_group_id

}

module "vpc" {
  source = "./modules/vpc"

  acm_certificate_arn = aws_acm_certificate_validation.validation.certificate_arn
}

resource "aws_acm_certificate_validation" "validation" {
  certificate_arn         = aws_acm_certificate_validation.validation.certificate_arn
  validation_record_fqdns = [for record in module.cert_validation.validation_dns_record : record.fqdn]
}

