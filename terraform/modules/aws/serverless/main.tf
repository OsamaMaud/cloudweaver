# AWS Serverless Module - Lambda functions

resource "aws_iam_role" "lambda_role" {
  name_prefix = "${var.project_name}-lambda-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

resource "aws_lambda_function" "main" {
  count            = var.function_count
  filename         = var.function_zip_path
  function_name    = "${var.project_name}-${var.function_names[count.index]}-${var.environment}"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = var.runtime
  timeout          = var.timeout
  memory_size      = var.memory_size

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [var.security_group_id]
  }

  environment {
    variables = merge(
      var.environment_variables,
      {
        ENVIRONMENT = var.environment
      }
    )
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.function_names[count.index]}-${var.environment}"
    }
  )
}

resource "aws_api_gateway_rest_api" "main" {
  count       = var.enable_api_gateway ? 1 : 0
  name        = "${var.project_name}-api-${var.environment}"
  description = "API Gateway for ${var.project_name}"

  tags = var.tags
}

resource "aws_api_gateway_deployment" "main" {
  count            = var.enable_api_gateway ? 1 : 0
  rest_api_id      = aws_api_gateway_rest_api.main[0].id
  stage_name       = var.environment

  depends_on = [aws_lambda_function.main]
}
