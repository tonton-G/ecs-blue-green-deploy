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
