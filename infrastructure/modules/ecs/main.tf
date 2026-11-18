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
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets = [
      var.private_subnet_1,
      var.private_subnet_2
    ]

    security_groups  = [var.ecs_security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "first"
    container_port   = 3000
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }
}


resource "aws_ecs_task_definition" "service" {
  family                   = "service"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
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
          protocol      = "tcp"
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
          name  = "DATABASE_URL"
          value = "postgres://fider:${var.db_password}@${var.endpoint}/fider?sslmode=require"
        },
        {
          name  = "JWT_SECRET"
          value = var.jwt_secret
        },
        {
          name  = "EMAIL_SMTP_HOST"
          value = "localhost"
        },
        {
          name  = "EMAIL_SMTP_PORT"
          value = "1025"
        },
        {
          name  = "EMAIL_SMTP_USERNAME"
          value = ""
        },
        {
          name  = "EMAIL_SMTP_PASSWORD"
          value = ""
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.fider.name
          "awslogs-region"        = "eu-west-2"
          "awslogs-stream-prefix" = "ecs/fider"
        }
      }
    }
  ])

  runtime_platform {
    operating_system_family = "LINUX"
  }
}

resource "aws_cloudwatch_log_group" "fider" {
  name = "fider"
}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole-main"
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "ecs-tasks.amazonaws.com"
        },
        "Action" : "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}