resource "aws_ecs_cluster" "main" {
  name = "fider-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}


resource "aws_ecs_service" "main" {
  name            = "fider-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.service.arn
  desired_count   = 1 
  iam_role        = aws_iam_role.ecs_task_execution_role.arn

  network_configuration {
  subnets = [
    var.private_subnet_1,
    var.private_subnet_2
  ]

  security_groups  = [var.ecs_security_group_id]
  assign_public_ip = false
}

  ordered_placement_strategy {
    type  = "binpack"
    field = "cpu"
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "first"
    container_port   = 3000
  }

  placement_constraints {
    type       = "memberOf"
    expression = "attribute:ecs.availability-zone in [us-west-2a, us-west-2b]"
  }
}


resource "aws_ecs_task_definition" "service" {
  family = "service"
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = 256
  memory = 512

  container_definitions = jsonencode([
    {
      name      = "first"
      image     = "${var.repository_url}:latest"
      cpu       = 10
      memory    = 256
      essential = true
      portMappings = [
        {
          containerPort = 3000
          protocol = "tcp"
        }
      ]
      environment = [
        {
          name  = "BASE_URL"
          value = "https://app.libaanolow.co.uk"
        },
        {
          name  = "EMAIL_NOREPLY"
          value = "noreply@yourdomain.com"
        },
        {
          name      = "DATABASE_URL"
          value = "postgres://fider:${var.db_password}@${var.endpoint}/fider?sslmode=require"
        },
        {
          name      = "JWT_SECRET"
          value = var.jwt_secret
        }
      ]
    }
  ])

  runtime_platform {
    operating_system_family = "LINUX"
  }
}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole"
  assume_role_policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "ecs-tasks.amazonaws.com"
            },
            "Action": "sts:AssumeRole"
        }
    ]
})
}

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}