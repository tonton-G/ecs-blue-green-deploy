output "repository_url" {
  description = "Repository URL, used as the image address"
  value       = aws_ecr_repository.main.repository_url
}

output "repository_arn" {
  description = "Repository ARN, for IAM policies"
  value       = aws_ecr_repository.main.arn
}