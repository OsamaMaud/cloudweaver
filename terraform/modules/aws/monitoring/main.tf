# AWS Monitoring Module - CloudWatch

resource "aws_cloudwatch_log_group" "main" {
  count             = var.create_log_group ? 1 : 0
  name              = "/aws/${var.project_name}/${var.environment}"
  retention_in_days = var.log_retention_days

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-logs-${var.environment}"
    }
  )
}

resource "aws_cloudwatch_dashboard" "main" {
  count          = var.create_dashboard ? 1 : 0
  dashboard_name = "${var.project_name}-dashboard-${var.environment}"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        properties = {
          metrics = []
          period  = 300
          stat    = "Average"
          region  = var.aws_region
          title   = "${var.project_name} - ${var.environment}"
        }
      }
    ]
  })
}

resource "aws_sns_topic" "alarms" {
  count             = var.create_sns_topic ? 1 : 0
  name_prefix       = "${var.project_name}-alarms-"
  kms_master_key_id = "alias/aws/sns"

  tags = var.tags
}

resource "aws_sns_topic_subscription" "alarm_email" {
  count     = var.create_sns_topic && var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alarms[0].arn
  protocol  = "email"
  endpoint  = var.alarm_email
}
