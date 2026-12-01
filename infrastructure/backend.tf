terraform {
  backend "s3" {
    bucket       = "libaan-ecs-terraform-state-463256610751"
    key          = "ecs-fider-project/infrastructure/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}