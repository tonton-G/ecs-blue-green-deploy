output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = aws_lb.main.dns_name
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix for CloudWatch alarm dimensions"
  value       = aws_lb.main.arn_suffix
}

output "blue_target_group_arn" {
  description = "Blue target group ARN"
  value       = aws_lb_target_group.main["blue"].arn
}

output "green_target_group_arn" {
  description = "Green target group ARN"
  value       = aws_lb_target_group.main["green"].arn
}

output "production_listener_rule_arn" {
  description = "Listener rule ECS rewrites during deployments"
  value       = aws_lb_listener_rule.production.arn
}