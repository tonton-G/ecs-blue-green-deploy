variable "region" {
  description = "Primary AWS region where all core resources will be provisioned"
  type        = string
  default     = "ap-southeast-1"
}

variable "state_bucket_suffix" {
  description = "Random hex suffix appended to the Terraform state S3 bucket name for global uniqueness without exposing the AWS account ID (e.g., a1b2c3d4)."
  type        = string
}

variable "github_owner" {
  description = "GitHub username or organization name that owns the repository"
  type        = string
}

variable "github_owner_id" {
  description = "Numeric GitHub user or organization ID used to lock down OIDC IAM trust conditions"
  type        = string
}

variable "github_repo" {
  description = "Name of the GitHub repository authorized to assume the AWS deployment IAM role."
  type        = string
  default     = "ecs-blue-green-deploy"
}

variable "github_repo_id" {
  description = "Numeric GitHub repository ID used in IAM OIDC claim conditions"
  type        = string
}

variable "alert_email" {
  description = "Email address for CloudWatch/SNS deployment alerts. Pass via TF_VAR_alert_email environment variable; never commit to version control."
  type        = string
}

variable "create_oidc_provider" {
  description = "GitHub OIDC provider"
  type        = bool
}