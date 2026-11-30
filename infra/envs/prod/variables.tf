variable "region" {
  description = "default region resources will be provisioned"
  type        = string
  default     = "ap-southeast-1"

  validation {
    condition     = var.region == "ap-southeast-1"
    error_message = "This project is locked to ap-southeast-1; the CI apply role denies every other region"
  }
}

variable "single_nat_gateway" {
  description = "Whether to provision a single shared NAT Gateway across all private subnets (true, cost-saving for dev) or one NAT Gateway per Availability Zone (false, high availability for prod)."
  type        = bool
  default     = false
}

variable "image_tag" {
  description = "Image tag to deploy, the short git SHA"
  type        = string
}

variable "alert_email" {
  description = "Email address subscribed to the alarm SNS topic"
  type        = string
}