output "bucket_name" {
  description = "Name of the S3 bucket created for this lab."
  value       = aws_s3_bucket.lab.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket created for this lab."
  value       = aws_s3_bucket.lab.arn
}

output "bucket_region" {
  description = "AWS region containing the bucket."
  value       = var.aws_region
}
