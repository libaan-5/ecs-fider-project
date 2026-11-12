terraform {
  backend "s3" {
    bucket       = "remote-backend-bucket"
    key          = "ecs-project/infrastructure/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}