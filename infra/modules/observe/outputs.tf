output "log_group_name" {
  description = "Log group the container writes to"
  value       = aws_cloudwatch_log_group.app.name
}
output "alarm_names" {
  description = "Rollback alarm names attached to the ECS service"
  value       = [aws_cloudwatch_metric_alarm.error_rate.alarm_name, aws_cloudwatch_metric_alarm.latency_p95.alarm_name]
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  value       = aws_sns_topic.main.arn
}