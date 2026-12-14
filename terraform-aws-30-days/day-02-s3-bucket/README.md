# Day 02: Create a Secure S3 Bucket with Terraform

## Objective

Use Terraform to create an Amazon S3 bucket, configure its security settings, verify those settings with AWS CLI, and destroy the lab bucket when finished.

This lab creates a real AWS resource. Review AWS costs and complete the cleanup steps after the lab.

## Learning Objectives

After this lab, you will be able to:

- Define an AWS resource in Terraform.
- Use a provider, input variable, data source, local value, resource reference, and output.
- Configure S3 public access protection, object ownership, versioning, encryption, and tags.
- Read a Terraform plan before applying it.
- Verify an AWS resource with AWS CLI.
- Destroy resources managed by Terraform.

## Prerequisites

- Day 01 completed: Terraform installed and AWS access verified.
- AWS CLI installed and configured for the Linux user running Terraform.
- AWS credentials or an IAM role with permission to create, configure, inspect, and delete an S3 bucket.
- Git repository available.

Check the active AWS identity:

~~~bash
aws sts get-caller-identity
~~~

Confirm the account ID is the account where you intend to run this lab. Ask your AWS administrator for only the S3 permissions needed for the lab. Do not use AWS root credentials.

If AWS access is not configured, follow the credentials section in [Day 01](../day-01-terraform-setup/README.md).

## Files

~~~text
day-02-s3-bucket/
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
├── .gitignore
└── .terraform.lock.hcl
~~~

| File | Purpose |
|---|---|
| main.tf | AWS provider, data source, S3 bucket, and bucket settings |
| variables.tf | AWS region input |
| outputs.tf | Bucket name, ARN, and region |
| .gitignore | Keeps local state and working files out of Git |
| .terraform.lock.hcl | Records selected provider version and checksums |

## S3 Security Settings in This Lab

The bucket configuration:

- Blocks public ACLs and public bucket policies.
- Enforces bucket-owner ownership and disables ACL-based access.
- Enables versioning.
- Enables default AES-256 server-side encryption for new objects.
- Adds tags so the resource can be identified.

AWS recommends keeping S3 Block Public Access enabled and disabling ACLs for most use cases. See [Amazon S3 security best practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html).

## Terraform Concepts

### Provider

The AWS provider is a Terraform plugin that communicates with AWS APIs. The provider uses your configured AWS credentials and region.

### Data source

A data source reads information from AWS without creating that information. This lab reads the current AWS account identity.

### Input variable

The aws_region variable lets you select the region without editing the provider block.

### Local value

A local value names a calculated expression for reuse. This lab builds a bucket name from a prefix, account ID, and region.

### Resource

A resource block describes infrastructure Terraform should create or manage. S3 bucket settings are separate Terraform resources so that Terraform can manage each setting clearly.

### Resource reference and dependency

The reference to aws_s3_bucket.lab.id connects each bucket setting to the bucket. Terraform uses these references to determine creation order.

### Terraform state

Terraform state records the resources managed by Terraform. This lab uses local state in terraform.tfstate. State may contain sensitive information and must not be committed to Git.

## Terraform Configuration

### main.tf

~~~hcl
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
  bucket_name = format(
    "%s-%s-%s",
    "lpandit-tf-day02",
    data.aws_caller_identity.current.account_id,
    var.aws_region
  )

  common_tags = {
    Project     = "terraform-aws-30-days"
    Lab         = "day-02-s3-bucket"
    ManagedBy   = "Terraform"
    Environment = "learning"
  }
}

resource "aws_s3_bucket" "lab" {
  bucket = local.bucket_name
  tags   = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket = aws_s3_bucket.lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "lab" {
  bucket = aws_s3_bucket.lab.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "lab" {
  bucket = aws_s3_bucket.lab.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "lab" {
  bucket = aws_s3_bucket.lab.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
~~~

### variables.tf

~~~hcl
variable "aws_region" {
  description = "AWS region where the lab bucket will be created."
  type        = string
  default     = "ap-south-1"
}
~~~

### outputs.tf

~~~hcl
output "bucket_name" {
  description = "Name of the S3 bucket created by this lab."
  value       = aws_s3_bucket.lab.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket created by this lab."
  value       = aws_s3_bucket.lab.arn
}

output "bucket_region" {
  description = "AWS region containing the bucket."
  value       = var.aws_region
}
~~~

### .gitignore

~~~gitignore
.terraform/
*.tfstate
*.tfstate.*
*.backup
crash.log
crash.*.log
*.tfvars
*.tfvars.json
override.tf
override.tf.json
*_override.tf
*_override.tf.json
.vscode/
.idea/
.DS_Store
~~~

Keep .terraform.lock.hcl in Git. Do not run terraform init -upgrade for this lab. Before initializing, check HashiCorp's current security bulletin. Its December 11, 2026 update recommended pinning dependencies, using official distribution channels, and temporarily avoiding automated upgrades while its investigation continued: [HashiCorp security bulletin](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems-updated-december-11-2026/78844/1).

## Step 1: Go to the Lab Directory

~~~bash
cd /home/lpandit/devops-labs/terraform-aws-30-days/day-02-s3-bucket
~~~

Check the AWS identity again if needed:

~~~bash
aws sts get-caller-identity
~~~

## Step 2: Reuse the Day 01 Provider Lock File

If the Day 01 lock file exists, copy it to pin the same AWS provider selection:

~~~bash
cp ../day-01-terraform-setup/.terraform.lock.hcl .
~~~

Commit the Day 02 lock file after initialization. Do not delete it to resolve unrelated errors.

## Step 3: Initialize, Format, and Validate

~~~bash
terraform init
terraform fmt
terraform validate
~~~

- terraform init prepares the directory and downloads the required provider.
- terraform fmt formats the Terraform files.
- terraform validate checks syntax and configuration consistency.

## Step 4: Review the Plan

~~~bash
terraform plan
~~~

Read the plan carefully. It should show creation of the S3 bucket and its settings. It should not show EC2 instances or unrelated resources.

## Step 5: Create the Bucket

~~~bash
terraform apply
~~~

Review the plan shown by Terraform. Type yes only if the planned resources match this lab.

Terraform prints the bucket name, bucket ARN, and region after a successful apply.

## Step 6: Verify the Bucket

Show the bucket name:

~~~bash
terraform output -raw bucket_name
~~~

Check the public access settings:

~~~bash
aws s3api get-public-access-block \
  --bucket "$(terraform output -raw bucket_name)"
~~~

All four values should be true: BlockPublicAcls, BlockPublicPolicy, IgnorePublicAcls, and RestrictPublicBuckets.

Check object ownership:

~~~bash
aws s3api get-bucket-ownership-controls \
  --bucket "$(terraform output -raw bucket_name)"
~~~

The ownership setting should be BucketOwnerEnforced.

Check versioning:

~~~bash
aws s3api get-bucket-versioning \
  --bucket "$(terraform output -raw bucket_name)"
~~~

The output should show Status as Enabled.

Check default encryption:

~~~bash
aws s3api get-bucket-encryption \
  --bucket "$(terraform output -raw bucket_name)"
~~~

The output should show the AES256 encryption algorithm.

## Step 7: Clean Up

This lab does not upload objects. Destroy the Terraform-managed resources after verification:

~~~bash
terraform destroy
~~~

Review the destroy plan and type yes only if it shows the Day 02 lab resources.

You can verify the bucket is gone with:

~~~bash
aws s3api head-bucket \
  --bucket "YOUR_BUCKET_NAME"
~~~

Replace YOUR_BUCKET_NAME with the name returned by terraform output -raw bucket_name. The command should no longer return successful bucket details.

If you uploaded objects during extra practice, delete all objects and object versions before destroying the bucket. AWS cannot delete a non-empty bucket.

## Troubleshooting

### AccessDenied

Check the identity:

~~~bash
aws sts get-caller-identity
~~~

The identity may lack permission for an S3 operation. Ask the AWS administrator for the minimum permissions needed by this lab.

### Bucket name is already taken

S3 bucket names must be globally unique. Change the lpandit-tf-day02 prefix in the bucket_name expression to a unique lowercase prefix, then review the new plan before applying.

### No valid credential sources found

Configure AWS credentials or sign in to the intended SSO profile. Run aws sts get-caller-identity to verify. Run Terraform as the same Linux user whose AWS profile is configured.

### terraform init selects an unexpected provider version

Check whether the Day 01 lock file was copied. Keep .terraform.lock.hcl in Git and avoid terraform init -upgrade.

### terraform destroy says the bucket is not empty

List the bucket contents:

~~~bash
aws s3 ls "s3://$(terraform output -raw bucket_name)" --recursive
~~~

Delete uploaded objects and versions, then run terraform destroy again.

## Verification Checklist

- [ ] aws sts get-caller-identity shows the intended account.
- [ ] terraform init succeeds.
- [ ] terraform fmt and terraform validate succeed.
- [ ] terraform plan shows only the Day 02 S3 resources.
- [ ] terraform apply creates the bucket.
- [ ] Public access block is enabled.
- [ ] Ownership is BucketOwnerEnforced.
- [ ] Versioning status is Enabled.
- [ ] Default encryption uses AES256.
- [ ] terraform destroy removes the lab resources.
- [ ] Credentials and state files are not staged for Git.

## Interview Questions

### What is an S3 bucket?

An S3 bucket is a container for objects stored in Amazon S3. Each object is identified by a key in the bucket.

### What does S3 versioning do?

Versioning preserves previous versions of objects when they are changed or deleted. It can help recover earlier data.

### How does this lab block public access?

It enables all four bucket-level S3 Block Public Access settings.

### What does BucketOwnerEnforced do?

It makes the bucket owner own objects and disables ACL-based access control.

### What is a Terraform data source?

A data source reads information from a provider or an existing resource. This lab reads the AWS account identity.

### Why commit .terraform.lock.hcl?

It records the selected provider version and checksums so future initialization can use the same provider selection.

### Why should Terraform state not be committed to Git?

State may contain sensitive infrastructure details. Keep it out of Git and use a protected remote backend when a team needs shared state.

## What I Learned

- How to create an AWS resource with Terraform.
- How providers, data sources, variables, locals, and outputs work.
- How resource references establish dependencies.
- How to configure S3 public access, ownership, versioning, and encryption.
- How to verify AWS settings using AWS CLI.
- How to review a plan and clean up infrastructure.
- Why Terraform state and AWS credentials must be protected.

## Git Workflow

From the repository root:

~~~bash
cd /home/lpandit/devops-labs/terraform-aws-30-days
git status
git add day-02-s3-bucket/
git commit -m "day-02: create secure S3 bucket with Terraform"
git push
~~~

Before pushing, confirm Git is not staging:

- AWS access keys or secret keys
- terraform.tfstate or terraform.tfstate.*
- The .terraform/ directory
- Private keys
- Secret values in .tfvars files

Commit the Terraform files, README, .gitignore, and .terraform.lock.hcl. Never commit credentials or state.
