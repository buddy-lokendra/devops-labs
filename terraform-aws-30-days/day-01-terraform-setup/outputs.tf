output "aws_account_id" {
  description = "AWS account ID Terraform authenticated to."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_caller_arn" {
  description = "ARN of the IAM user or role Terraform authenticated as."
  value       = data.aws_caller_identity.current.arn
}

output "availability_zones" {
  description = "Available availability zones in the selected region."
  value       = data.aws_availability_zones.available.names
}
