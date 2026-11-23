variable "name" {
  description = "Name prefix for all network resources"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.20.0.0/16"
}

variable "cidr_block" {
  description = "public CIDR block"
  type        = string
  default     = "0.0.0.0/0"
}

variable "app_port" {
  description = "Container port of ALB"
  type        = number
  default     = 3000
}

variable "single_nat_gateway" {
  description = "Whether to provision a single shared NAT Gateway across all private subnets (true, cost-saving for dev) or one NAT Gateway per Availability Zone (false, high availability for prod)."
  type        = bool
  default     = true
}

