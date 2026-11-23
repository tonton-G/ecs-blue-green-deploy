variable "name" {
  description = "Name of prefix for ALB resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the target groups"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID attached to the ALB"
  type        = string
}

variable "app_port" {
  description = "Container port the target groups forward to"
  type        = number
  default     = 3000
}

variable "health_check_path" {
  description = "Path the target groups health check"
  type        = string
  default     = "/health"
}

variable "deletion_protection" {
  description = "Block ALB deletion; true for long-lived environments"
  type        = bool
  default     = false
}