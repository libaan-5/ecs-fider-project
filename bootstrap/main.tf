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

data "aws_iam_policy_document" "describe_az" {
  statement {
    effect = "Allow"
    actions = [
      "ec2:DescribeAvailabilityZones"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "describe_az_policy" {
  name   = "describe_az_policy"
  policy = data.aws_iam_policy_document.describe_az.json
}

resource "aws_iam_role_policy_attachment" "describe_az_attachment_policy" {
  role       = aws_iam_role.githubOIDC_role.name
  policy_arn = aws_iam_policy.describe_az_policy.arn
}
