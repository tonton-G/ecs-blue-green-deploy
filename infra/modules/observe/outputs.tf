output "log_group_name" {
  description = "Log group the container writes to"
  value       = aws_cloudwatch_log_group.app.name
}