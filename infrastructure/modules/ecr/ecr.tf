resource "aws_ecr_repository" "ecs_fider_repo" {
  name                 = "ecs_fider_repo"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

