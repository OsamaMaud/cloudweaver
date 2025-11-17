output "lambda_function_arns" {
  description = "Lambda function ARNs"
  value       = aws_lambda_function.main[*].arn
}

output "lambda_function_names" {
  description = "Lambda function names"
  value       = aws_lambda_function.main[*].function_name
}

output "api_gateway_id" {
  description = "API Gateway ID"
  value       = try(aws_api_gateway_rest_api.main[0].id, "")
}

output "api_gateway_invoke_url" {
  description = "API Gateway invoke URL"
  value       = try(aws_api_gateway_deployment.main[0].invoke_url, "")
}
