output "state_bucket_name" {
  description = "Name of the S3 bucket storing Terraform remote state"
  value       = aws_s3_bucket.state.id

}

output "state_bucket_arn" {
  description = "ARN of the S3 bucket storing Terraform remote state"
  value       = aws_s3_bucket.state.arn
}

output "ecr_repository_url" {
  description = "Image address for docker push and the task definition"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ECR repository ARN, for checking the deploy role policy"
  value       = module.ecr.repository_arn
}