terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

locals {
  bucket_name = "lpandit-tf-day03-${data.aws_caller_identity.current.account_id}-${var.aws_region}"

  common_tags = {
    Project   = "terraform-aws-30-days"
    Lab       = "day-03-terraform-state"
    ManagedBy = "Terraform"
  }
}

resource "aws_s3_bucket" "practice" {
  bucket = local.bucket_name
  tags   = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "practice" {
  bucket = aws_s3_bucket.practice.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
