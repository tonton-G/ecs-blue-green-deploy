variable "name" {
  description = "Prefix for cluster, service, family and role names"
  type        = string
}

variable "repository_name" {
  description = "ECR repo name"
  type        = string
  default     = "blue-green-app"
}

variable "image_tag" {
  description = "Image tag to deploy, short git SHA"
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{7,40}$", var.image_tag))
    error_message = "image_tag must be the git SHA the image was built from (the tag pushed to ECR), not a placeholder"
  }
}

variable "app_port" {
  description = "Container port"
  type        = number
  default     = 3000
}

variable "cpu" {
  description = "Task CPU unit"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Task memory in MiB"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of running tasks"
  type        = number
  default     = 2
}

variable "fail_rate" {
  description = "FAIL_RATE env var for the app"
  type        = string
  default     = "0"
}

variable "delay_ms" {
  description = "DELAY_MS env var for the app"
  type        = string
  default     = "0"
}

variable "log_group_name" {
  description = "CloudWatch log group for container logs"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet ids for task"
  type        = list(string)
}

variable "task_security_group_id" {
  description = "Security group ID for tasks"
  type        = string
}

variable "blue_target_group_arn" {
  description = "Blue target group ARN"
  type        = string
}

variable "green_target_group_arn" {
  description = "Green target group ARN"
  type        = string
}

variable "production_listener_rule_arn" {
  description = "Listener rule ECS rewrites during deployments"
  type        = string
}

variable "alarm_names" {
  description = "Names of CloudWatch alarms that trigger a deployment rollback"
  type        = list(string)
}