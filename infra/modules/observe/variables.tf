variable "name" {
  description = "Service name used in the log group path"
  type        = string
}

variable "retention_in_days" {
  description = "Days to keep container logs"
  type        = number
  default     = 7
}

variable "alert_email" {
  description = "Email address subscribed to the alarm of SNS topic"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix used as the LoadBalancer dimension in alarms"
  type        = string
}