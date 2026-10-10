module "acm" {
  source = "./modules/acm"
}

module "ecr" {
  source = "./modules/ecr"
}

module "ecs" {
  source = "./modules/ecs"
}

module "rds" {
  source = "./modules/rds"
}

module "vpc" {
  source = "./modules/vpc"
}
