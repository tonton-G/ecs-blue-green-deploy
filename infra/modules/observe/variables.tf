variable "name" {
  description = "Service name used in the log group path"
  type        = string
}

variable "retention_in_days" {
  description = "Days to keep container logs"
  type        = number
  default     = 7
}