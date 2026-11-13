resource "aws_iam_role" "githubOIDC_role" {
  name = "githubOIDC_role"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            "token.actions.githubusercontent.com:sub" = "repo:libaan-5@148897102/ecs-project@1359531802:ref:refs/heads/main"
          }
        }
      },
    ]
  })
}

resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com",
  ]
}

data "aws_iam_policy_document" "actions_to_ecr_policy" {
  statement {
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "ecr:CompleteLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:InitiateLayerUpload",
      "ecr:BatchCheckLayerAvailability",
      "ecr:PutImage",
      "ecr:BatchGetImage"
    ]

    resources = [
      "arn:aws:ecr:eu-west-2:463256610751:repository/ecs_fider_repo"
    ]
  }
}

resource "aws_iam_policy" "actions_to_ecr_attachment_policy" {
  name   = "actions_to_ecr_attachment_policy"
  policy = data.aws_iam_policy_document.actions_to_ecr_policy.json
}

resource "aws_iam_role_policy_attachment" "actions_to_aws_attachment" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.actions_to_ecr_attachment_policy.arn
}

data "aws_iam_policy_document" "backend_s3" {
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]

    resources = ["arn:aws:s3:::libaan-ecs-terraform-state-463256610751"]

    condition {
      test     = "StringEquals"
      variable = "s3:prefix"

      values = [
        "ecs-project/infrastructure/terraform.tfstate" 
      ]
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject", 
      "s3:PutObject"
    ]

    resources = [
      "arn:aws:s3:::libaan-ecs-terraform-state-463256610751/ecs-project/infrastructure/terraform.tfstate"
    ]
  }

  statement {
    effect = "Allow"
    actions = [
        "s3:GetObject", 
        "s3:PutObject",
        "s3:DeleteObject"
    ]

    resources = [
        "arn:aws:s3:::libaan-ecs-terraform-state-463256610751/ecs-project/infrastructure/terraform.tfstate.tflock"
    ]
  }
}

resource "aws_iam_policy" "backend_s3_policy" {
  name   = "backend_s3_policy"
  policy = data.aws_iam_policy_document.backend_s3.json
}

resource "aws_iam_role_policy_attachment" "backend_s3_attachment_policy" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.backend_s3_policy.arn
}

# 
data "aws_iam_policy_document" "github_actions_permissions" {
  # EC2 (describe_az)
  statement {
    effect = "Allow"
    actions = [
      "ec2:DescribeAvailabilityZones"
    ]

    resources = ["*"]
  }

  # CREATE ACM CERT
  statement {
    effect = "Allow"
    actions = [
      "acm:RequestCertificate",
      "acm:DeleteCertificate",
      "acm:DescribeCertificate",
      "acm:ListTagsForCertificate"
    ]

    resources = [
      "arn:aws:acm:eu-west-2:463256610751:certificate/*",
      "arn:aws:acm:eu-west-2:463256610751:certificate/1ecb871a-40ed-43a0-9551-73ced78c2721"]
  }

  # CREATE ECR REPO
  statement {
    effect = "Allow"
    actions = [
      "ecr:CreateRepository",
      "ecr:DescribeRepositories",
      "ecr:ListTagsForResource"
    ]

    resources = ["arn:aws:ecr:eu-west-2:463256610751:repository/ecs_fider_repo"]
  }

  # CREATE ECS CLUSTER
  statement {
    effect = "Allow"
    actions = [
      "ecs:CreateCluster",
      "ecs:DescribeClusters"
    ]

    resources = ["arn:aws:ecs:eu-west-2:463256610751:cluster/fider-cluster"]
  }

  # CREATE CLOUDWATCH LOGS
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:DescribeLogGroup"
    ]

    resources = [
      "arn:aws:logs:eu-west-2:463256610751:log-group:fider",
      "arn:aws:logs:eu-west-2:463256610751:log-group::log-stream",
      "*"
    ]
  }

  # CREATE ECS TASK EXECUTION ROLE
  statement {
    effect = "Allow"
    actions = [
      "iam:CreateRole",
      "iam:GetRole",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies"
    ]

    resources = ["arn:aws:iam::463256610751:role/ecsTaskExecutionRole-main"]
  }

  # CREATE VPC
  statement {
    effect = "Allow"
    actions = [
      "ec2:CreateVpc",
      "ec2:CreateTags"
    ]

    resources = ["arn:aws:ec2:eu-west-2:463256610751:vpc/*"]
  }

  # ALLOCATE AND DESCRIBE ELASTIC IP
  statement {
    effect = "Allow"
    actions = [
      "ec2:AllocateAddress",
      "ec2:DescribeAddresses",
      "ec2:DescribeAddressesAttribute"
    ]

    resources = [
      "arn:aws:ec2:eu-west-2:463256610751:elastic-ip/*",
      "*"
    ]
  }

  # S3 (ALB)
  statement {
    effect = "Allow"
    actions = [
      "s3:CreateBucket",
      "s3:DeleteBucket",
      "s3:ListBucket",
      "s3:GetBucketPolicy",
      "s3:GetBucketAcl",
      "s3:GetBucketCORS",
      "s3:GetBucketWebsite"
    ]

    resources = ["arn:aws:s3:::ecs-alb-access-logss-libaan-2026"]
  }
}

resource "aws_iam_policy" "github_actions_permissions_policy" {
  name   = "github_actions_permissions_policy"
  policy = data.aws_iam_policy_document.github_actions_permissions.json
}

resource "aws_iam_role_policy_attachment" "github_actions_permissions_attachment" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.github_actions_permissions_policy.arn
}

data "aws_iam_policy_document" "acm_request_certificate" {
  statement {
    effect = "Allow"
    actions = [
      "acm:RequestCertificate"
    ]

    resources = ["arn:aws:acm:eu-west-2:463256610751:certificate/*"]
  }
}

data "aws_iam_policy_document" "ecr_create_repo" {
  statement {
    effect = "Allow"
    actions = [
      "ecr:CreateRepository"
    ]

    resources = ["arn:aws:ecr:eu-west-2:463256610751:repository/ecs_fider_repo"]
  }
}

data "aws_iam_policy_document" "ecs_create_cluster" {
  statement {
    effect = "Allow"
    actions = [
      "ecs:CreateCluster"
    ]

    resources = ["arn:aws:ecs:eu-west-2:463256610751:cluster/fider-cluster"]
  }
}

data "aws_iam_policy_document" "cloudwatch_create_logs" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup"
    ]

    resources = ["arn:aws:logs:eu-west-2:463256610751:log-group:fider"]
  }
}

data "aws_iam_policy_document" "create_ecs_task_execution_role" {
  statement {
    effect = "Allow"
    actions = [
      "iam:CreateRole"
    ]

    resources = ["arn:aws:iam::463256610751:role/ecsTaskExecutionRole-main"]
  }
}

data "aws_iam_policy_document" "create_vpc" {
  statement {
    effect = "Allow"
    actions = [
      "ec2:CreateVpc"
    ]

    resources = ["arn:aws:ec2:eu-west-2:463256610751:vpc/*"]
  }
}

data "aws_iam_policy_document" "ec2_allocate_address" {
  statement {
    effect = "Allow"
    actions = [
      "ec2:AllocateAddress"
    ]

    resources = ["arn:aws:ec2:eu-west-2:463256610751:elastic-ip/*"]
  }
}

data "aws_iam_policy_document" "alb_s3_bucket" {
  statement {
    effect = "Allow"
    actions = [
      "s3:CreateBucket"
    ]

    resources = ["arn:aws:s3:::ecs-alb-access-logss-libaan-2026"]
  }
}


# ACM
resource "aws_iam_policy" "acm_request_certificate" {
  name   = "acm-request-certificate"
  policy = data.aws_iam_policy_document.acm_request_certificate.json
}

resource "aws_iam_role_policy_attachment" "acm_request_certificate" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.acm_request_certificate.arn
}

# ECR
resource "aws_iam_policy" "ecr_create_repo" {
  name   = "ecr-create-repo"
  policy = data.aws_iam_policy_document.ecr_create_repo.json
}

resource "aws_iam_role_policy_attachment" "ecr_create_repo" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.ecr_create_repo.arn
}

# ECS
resource "aws_iam_policy" "ecs_create_cluster" {
  name   = "ecs-create-cluster"
  policy = data.aws_iam_policy_document.ecs_create_cluster.json
}

resource "aws_iam_role_policy_attachment" "ecs_create_cluster" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.ecs_create_cluster.arn
}

# CloudWatch Logs
resource "aws_iam_policy" "cloudwatch_create_logs" {
  name   = "cloudwatch-create-logs"
  policy = data.aws_iam_policy_document.cloudwatch_create_logs.json
}

resource "aws_iam_role_policy_attachment" "cloudwatch_create_logs" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.cloudwatch_create_logs.arn
}

# IAM
resource "aws_iam_policy" "create_ecs_task_execution_role" {
  name   = "create-ecs-task-execution-role"
  policy = data.aws_iam_policy_document.create_ecs_task_execution_role.json
}

resource "aws_iam_role_policy_attachment" "create_ecs_task_execution_role" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.create_ecs_task_execution_role.arn
}

# VPC
resource "aws_iam_policy" "create_vpc" {
  name   = "create-vpc"
  policy = data.aws_iam_policy_document.create_vpc.json
}

resource "aws_iam_role_policy_attachment" "create_vpc" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.create_vpc.arn
}

# Elastic IP
resource "aws_iam_policy" "ec2_allocate_address" {
  name   = "ec2-allocate-address"
  policy = data.aws_iam_policy_document.ec2_allocate_address.json
}

resource "aws_iam_role_policy_attachment" "ec2_allocate_address" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.ec2_allocate_address.arn
}

# ALB S3 bucket
resource "aws_iam_policy" "alb_s3_bucket" {
  name   = "alb-s3-bucket"
  policy = data.aws_iam_policy_document.alb_s3_bucket.json
}

resource "aws_iam_role_policy_attachment" "alb_s3_bucket" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.alb_s3_bucket.arn
}
