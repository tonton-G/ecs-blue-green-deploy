output "alb_dns_name" {
  description = "Public DNS name of the ALB"
  value       = module.alb.alb_dns_name
}

output "cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs_service.cluster_name
}

output "service_name" {
  description = "ECS service name"
  value       = module.ecs_service.service_name
}

output "task_definition_family" {
  description = "Task definition family"
  value       = module.ecs_service.task_definition_family
}

output "blue_target_group_arn" {
  description = "Blue target group ARN"
  value       = module.alb.blue_target_group_arn
}

output "green_target_group_arn" {
  description = "Green target group ARN"
  value       = module.alb.green_target_group_arn
}

output "production_listener_rule_arn" {
  description = "Listener rule ECS rewrites during deployments"
  value       = module.alb.production_listener_rule_arn
}