output "log_group_name" {
  description = "CloudWatch log group name"
  value       = try(aws_cloudwatch_log_group.main[0].name, "")
}

output "log_group_arn" {
  description = "CloudWatch log group ARN"
  value       = try(aws_cloudwatch_log_group.main[0].arn, "")
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alarms"
  value       = try(aws_sns_topic.alarms[0].arn, "")
}

output "dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = try("https://console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main[0].dashboard_name}", "")
}
