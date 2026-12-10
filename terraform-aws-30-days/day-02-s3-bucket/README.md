# Day 02: Secure S3 Bucket with Terraform

## Objective

Create an S3 bucket with Terraform, keep public access blocked, enable
server-side encryption and versioning, verify the configuration, and destroy
the bucket after the lab.

## Prerequisites

- Day 01 lab completed
- Terraform and AWS CLI installed
- AWS credentials configured
- AWS identity allowed to create, configure, inspect, and delete an S3 bucket

Ask your AWS administrator for the minimum permissions required for this lab.
Do not use root credentials or commit AWS credentials to Git.

## What I Built

Terraform creates one S3 bucket and configures:

- Public access block
- Bucket-owner enforced object ownership
- Versioning
- Default server-side encryption using AES-256
- Project and lab tags

The bucket name includes the AWS account ID and region to make it unique for
this account and region.

## Files

- `main.tf` — AWS provider, bucket, and bucket security configuration
- `variables.tf` — AWS region input
- `outputs.tf` — bucket name, ARN, and region
- `.gitignore` — excludes local state and Terraform working files

## Step 1: Check AWS Access

```bash
aws sts get-caller-identity
Confirm this is the AWS account where you intend to create the lab bucket.
Step 2: Initialize and Review
Run these commands from this directory:
terraform init
terraform fmt
terraform validate
terraform plan
Read the plan. It should show the S3 bucket and its configuration being
created. It should not show EC2 instances or unrelated resources.
Step 3: Create the Bucket
terraform apply
Review the plan again. Type yes only if it shows the expected lab resources.
Step 4: Verify in AWS
Get the bucket name from Terraform:
terraform output -raw bucket_name
Check that public access is blocked:
aws s3api get-public-access-block \
  --bucket "$(terraform output -raw bucket_name)"
Check versioning:
aws s3api get-bucket-versioning \
  --bucket "$(terraform output -raw bucket_name)"
Check default encryption:
aws s3api get-bucket-encryption \
  --bucket "$(terraform output -raw bucket_name)"
The versioning output should show Enabled. The encryption output should show
AES256.
Step 5: Clean Up
This lab does not upload objects. Destroy the bucket when verification is
complete:
terraform destroy
Review the destroy plan and type yes to confirm. Verify that the bucket is
gone:
aws s3api head-bucket \
  --bucket "YOUR_BUCKET_NAME"
After deletion, head-bucket should return an error indicating that the bucket
cannot be found or accessed. Replace YOUR_BUCKET_NAME with the name from
terraform output -raw bucket_name.

If you upload any objects during extra practice, delete them before destroying
the bucket.
Verification Checklist
- [ ] terraform validate completes without errors.
- [ ] terraform apply creates the bucket.
- [ ] Public access block is enabled.
- [ ] Versioning status is Enabled.
- [ ] Default encryption uses AES256.
- [ ] terraform destroy removes the bucket.
What I Learned
- How to create an AWS resource with Terraform
- How Terraform references one resource from another
- How to block public access to an S3 bucket
- How to enable versioning and default encryption
- How Terraform outputs help find resource details
- Why a Terraform plan should be reviewed before applying
Interview Notes
Why use Terraform for an S3 bucket?
Terraform keeps the bucket configuration in code, so it can be reviewed,
recreated, and tracked in Git.
What does S3 versioning do?
Versioning keeps multiple versions of an object when it is changed or deleted.
It can help recover from accidental changes or deletions.
What does the public access block do?
It prevents public ACLs or bucket policies from making this bucket publicly
accessible.
What is the purpose of terraform plan?
It previews the changes Terraform intends to make before apply performs them.
Git Safety
Before committing, check the files:
git status
Commit the Terraform configuration and .terraform.lock.hcl. Do not commit
.terraform/, Terraform state files, AWS credentials, or secret values.
