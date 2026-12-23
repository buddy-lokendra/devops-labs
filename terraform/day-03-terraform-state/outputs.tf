output "bucket_name" {
  description = "Name of the S3 bucket managed by this lab."
  value       = aws_s3_bucket.practice.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket managed by this lab."
  value       = aws_s3_bucket.practice.arn
}
