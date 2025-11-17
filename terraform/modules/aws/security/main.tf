# AWS Security Module - IAM roles and policies

resource "aws_iam_role" "app_role" {
  count       = var.create_app_role ? 1 : 0
  name_prefix = "${var.project_name}-app-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "app_policy" {
  count       = var.create_app_role ? 1 : 0
  name_prefix = "${var.project_name}-app-policy-"
  role        = aws_iam_role.app_role[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${var.project_name}-*",
          "arn:aws:s3:::${var.project_name}-*/*"
        ]
      }
    ]
  })
}

resource "aws_kms_key" "main" {
  count                   = var.create_kms_key ? 1 : 0
  description             = "${var.project_name} KMS key"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-key-${var.environment}"
    }
  )
}

resource "aws_kms_alias" "main" {
  count         = var.create_kms_key ? 1 : 0
  name          = "alias/${var.project_name}-${var.environment}"
  target_key_id = aws_kms_key.main[0].key_id
}

resource "aws_secretsmanager_secret" "main" {
  count                   = length(var.secrets) > 0 ? 1 : 0
  name_prefix             = "${var.project_name}-"
  kms_key_id              = var.create_kms_key ? aws_kms_key.main[0].id : ""
  recovery_window_in_days = 7

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-secrets-${var.environment}"
    }
  )
}
