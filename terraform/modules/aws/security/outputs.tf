output "app_role_arn" {
  description = "Application IAM role ARN"
  value       = try(aws_iam_role.app_role[0].arn, "")
}

output "kms_key_id" {
  description = "KMS key ID"
  value       = try(aws_kms_key.main[0].id, "")
}

output "kms_key_arn" {
  description = "KMS key ARN"
  value       = try(aws_kms_key.main[0].arn, "")
}

output "secrets_arn" {
  description = "Secrets Manager secret ARN"
  value       = try(aws_secretsmanager_secret.main[0].arn, "")
}
