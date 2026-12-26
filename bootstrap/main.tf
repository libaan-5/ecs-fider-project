resource "aws_ecr_repository" "ecs_fider_repo" {
  name                 = "ecs_fider_repo"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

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
            "token.actions.githubusercontent.com:sub" = "repo:libaan-5@148897102/ecs-fider-project@1359531802:ref:refs/heads/main"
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
        "ecs-fider-project/infrastructure/terraform.tfstate"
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
      "arn:aws:s3:::libaan-ecs-terraform-state-463256610751/ecs-fider-project/infrastructure/terraform.tfstate"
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
      "arn:aws:s3:::libaan-ecs-terraform-state-463256610751/ecs-fider-project/infrastructure/terraform.tfstate.tflock"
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
      "ecr:ListTagsForResource",
      "ecr:DeleteRepository"
    ]

    resources = ["arn:aws:ecr:eu-west-2:463256610751:repository/ecs_fider_repo"]
  }

  # CREATE ECS CLUSTER
  statement {
    effect = "Allow"
    actions = [
      "ecs:CreateCluster",
      "ecs:DescribeClusters",
      "ecs:DeleteCluster"
    ]

    resources = ["arn:aws:ecs:eu-west-2:463256610751:cluster/fider-cluster"]
  }

  # CREATE CLOUDWATCH LOGS
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:DescribeLogGroup",
      "logs:DescribeLogGroups",
      "logs:ListTagsForResource",
      "logs:DeleteLogGroup"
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
      "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole",
      "iam:DeleteRole",
      "iam:*"
    ]

    resources = ["arn:aws:iam::463256610751:role/ecsTaskExecutionRole-main"]
  }

  # CREATE VPC
  statement {
    effect = "Allow"
    actions = [
      "ec2:CreateVpc",
      "ec2:CreateTags",
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcAttribute",
      "ec2:DeleteVpc",
      "ec2:*"
    ]

    resources = [
      "arn:aws:ec2:eu-west-2:463256610751:vpc/*",
      "*"
    ]
  }

  # ALLOCATE AND DESCRIBE ELASTIC IP
  statement {
    effect = "Allow"
    actions = [
      "ec2:AllocateAddress",
      "ec2:DescribeAddresses",
      "ec2:DescribeAddressesAttribute",
      "ec2:ReleaseAddress"
    ]

    resources = [
      "arn:aws:ec2:eu-west-2:463256610751:elastic-ip/*",
      "*"
    ]
  }

  # ALLOCATE AND DESCRIBE ELASTIC IP
  statement {
    effect = "Allow"
    actions = [
      "rds:CreateDBSubnetGroup",
      "*"
    ]

    resources = [
      "arn:aws:rds:eu-west-2:463256610751:subgrp:fider-db-subnet-group",
      "*"
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "elasticloadbalancing:DescribeLoadBalancers",
      "*"
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "elasticloadbalancing:DescribeTargetGroups",
      "*"
    ]

    resources = ["*"]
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
      "s3:GetBucketWebsite",
      "s3:GetBucketVersioning",
      "s3:GetAccelerateConfiguration",
      "s3:GetBucketRequestPayment",
      "s3:GetBucketLogging",
      "s3:GetLifecycleConfiguration",
      "s3:GetReplicationConfiguration",
      "s3:PutLifecycleConfiguration",
      "s3:DeleteBucketPolicy",
      "s3:PutBucketTagging",
      "s3:DeleteBucketWebsite",
      "s3:*"
    ]

    resources = ["arn:aws:s3:::ecs-alb-access-logss-libaan-2026"]
  }

  statement {
    effect  = "Allow"
    actions = ["elasticloadbalancing:DescribeTargetGroups "]

    resources = ["*"]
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