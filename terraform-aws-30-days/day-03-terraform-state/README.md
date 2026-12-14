# Day 03: Terraform State Basics

## Objective

Learn how Terraform state maps Terraform configuration to real AWS resources. In this lab, Terraform creates an S3 bucket, records it in local state, and safely renames the Terraform resource addresses without replacing the AWS bucket.

## What This Lab Builds

Terraform manages:

- One S3 bucket
- A bucket-level public access block

The bucket is private and tagged. This lab does not upload objects. The AWS bucket is a real resource and may incur charges, so destroy it at the end.

## Learning Objectives

After completing this lab, you will be able to:

- Explain what Terraform state is and why Terraform uses it.
- Find resources recorded in state.
- Inspect the attributes Terraform records for a resource.
- Distinguish a Terraform resource address from an AWS resource name.
- Rename a Terraform resource address with the terraform state mv command.
- Use terraform plan to confirm a state move did not replace infrastructure.
- Keep state and state backups out of Git.

## Prerequisites

- Day 01 completed: Terraform and AWS access configured.
- Day 02 completed: basic S3 resource experience.
- Terraform and AWS CLI installed.
- AWS credentials configured for the Linux user running Terraform.
- AWS identity allowed to create, configure, inspect, and delete an S3 bucket.

Verify the AWS identity:

~~~bash
aws sts get-caller-identity
~~~

Confirm the account ID is the account where you intend to run the lab. Do not use AWS root credentials. Ask your administrator for the minimum permissions required.

## Project Structure

~~~text
day-03-terraform-state/
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
├── .gitignore
└── .terraform.lock.hcl
~~~

| File | Purpose |
|---|---|
| main.tf | AWS provider, data source, bucket, and public access block |
| variables.tf | AWS region input |
| outputs.tf | Bucket name and ARN |
| .gitignore | Excludes local state and working files from Git |
| .terraform.lock.hcl | Records the selected AWS provider; commit this file |

## Architecture

~~~text
Terraform configuration (.tf files)
                |
                v
       Terraform AWS provider
                |
                v
            AWS account
                |
                v
          S3 lab bucket

Local Terraform state records which AWS resources this configuration manages.
~~~

## Concepts

### Configuration

Terraform configuration is the desired infrastructure described in .tf files. In this lab, it describes one S3 bucket and its public access block.

### Terraform state

Terraform state is Terraform's record of managed resources and their attributes. It maps a Terraform address, such as aws_s3_bucket.state_lab, to the real S3 bucket in AWS.

Terraform uses state when it compares configuration with the infrastructure it manages and calculates changes for a plan.

### Configuration, state, and real infrastructure

These are related but different:

- Configuration describes the desired setup.
- State records Terraform's view of managed resources.
- AWS contains the actual bucket.

Deleting a local state file does not delete the AWS bucket. Manually editing state can also make Terraform's record inconsistent with AWS. Use Terraform state commands instead.

### Local state

By default, Terraform writes state to terraform.tfstate in the current directory. The file can include sensitive infrastructure information. Do not commit it to Git or share its contents.

### Resource address

A Terraform address identifies a resource in the configuration:

~~~text
aws_s3_bucket.state_lab
~~~

Here, aws_s3_bucket is the resource type and state_lab is the Terraform label. The label is not the S3 bucket name in AWS.

### Resource rename

If a Terraform resource label changes, the resource gets a new address. Terraform may otherwise treat the new address as a new resource and propose replacing the old one. terraform state mv tells Terraform that the old and new addresses refer to the same real resource.

### State backup

A state backup can help recover from a mistake. Treat it like the state file itself: keep it private and outside Git.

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
    "lpandit-tf-day03",
    data.aws_caller_identity.current.account_id,
    var.aws_region
  )

  common_tags = {
    Project   = "terraform-aws-30-days"
    Lab       = "day-03-terraform-state"
    ManagedBy = "Terraform"
  }
}

resource "aws_s3_bucket" "state_lab" {
  bucket = local.bucket_name
  tags   = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "state_lab" {
  bucket = aws_s3_bucket.state_lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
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
  description = "Name of the S3 bucket managed by this lab."
  value       = aws_s3_bucket.state_lab.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket managed by this lab."
  value       = aws_s3_bucket.state_lab.arn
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

Keep .terraform.lock.hcl in Git. Do not run terraform init -upgrade for this lab. Check HashiCorp's current security bulletin before changing Terraform or provider versions. Its December 11, 2026 update recommended pinning dependencies, using official distribution channels, and temporarily avoiding automated upgrades while its investigation continued: [HashiCorp security bulletin](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems-updated-december-11-2026/78844/1).

## Step 1: Go to the Lab Directory

~~~bash
cd /home/lpandit/devops-labs/terraform-aws-30-days/day-03-terraform-state
~~~

Check the current AWS identity:

~~~bash
aws sts get-caller-identity
~~~

## Step 2: Initialize and Review the Configuration

~~~bash
terraform init
terraform fmt
terraform validate
terraform plan
~~~

Read the plan. It should propose creating the Day 03 S3 bucket and its public access block only.

## Step 3: Create the Resources

~~~bash
terraform apply
~~~

Review the plan and type yes only if it shows the expected Day 03 resources.

## Step 4: Inspect Terraform State

List the addresses Terraform is tracking:

~~~bash
terraform state list
~~~

You should see addresses similar to:

~~~text
data.aws_caller_identity.current
aws_s3_bucket.state_lab
aws_s3_bucket_public_access_block.state_lab
~~~

Inspect the bucket attributes recorded in state:

~~~bash
terraform state show aws_s3_bucket.state_lab
~~~

You can confirm the local state file exists:

~~~bash
ls -l terraform.tfstate
~~~

Never edit terraform.tfstate by hand. Do not paste its contents into chat or commit it to Git.

## Step 5: Back Up the State Before Renaming

Make a temporary backup outside the repository:

~~~bash
cp terraform.tfstate /tmp/day-03-state-before-rename.backup
~~~

This file may contain sensitive data. Keep it private and do not upload it.

## Step 6: Rename the Terraform Resource Addresses

Change the Terraform labels in the configuration and output references:

~~~bash
sed -i 's/state_lab/practice/g' main.tf outputs.tf
~~~

Format and validate the updated files:

~~~bash
terraform fmt
terraform validate
~~~

Now move both addresses in Terraform state:

~~~bash
terraform state mv aws_s3_bucket.state_lab aws_s3_bucket.practice
terraform state mv aws_s3_bucket_public_access_block.state_lab aws_s3_bucket_public_access_block.practice
~~~

The state move changes Terraform's address for each resource. It does not rename the S3 bucket in AWS.

## Step 7: Confirm the Rename Did Not Replace the Bucket

List the new addresses:

~~~bash
terraform state list
~~~

Expected managed resource addresses:

~~~text
aws_s3_bucket.practice
aws_s3_bucket_public_access_block.practice
~~~

Review the plan:

~~~bash
terraform plan
~~~

Expected result: no changes. The plan should not propose destroying or replacing the S3 bucket.

If Terraform proposes replacement, do not apply. Check the labels in main.tf and outputs.tf, and confirm both terraform state mv commands succeeded.

## Step 8: Verify the AWS Bucket

Display its name:

~~~bash
terraform output -raw bucket_name
~~~

Verify public access settings:

~~~bash
aws s3api get-public-access-block \
  --bucket "$(terraform output -raw bucket_name)"
~~~

The four settings should be true:

- BlockPublicAcls
- BlockPublicPolicy
- IgnorePublicAcls
- RestrictPublicBuckets

## Cleanup

This lab does not upload objects. Destroy the bucket and its public access block when finished:

~~~bash
terraform destroy
~~~

Review the destroy plan and type yes to confirm.

Then inspect the state list:

~~~bash
terraform state list
~~~

No managed AWS resources from this lab should remain. Terraform can retain a data source record until the next refresh; a data source is not a created AWS resource.

## Troubleshooting

### AccessDenied

Check which AWS identity is active:

~~~bash
aws sts get-caller-identity
~~~

Ask your AWS administrator to grant the minimum S3 permissions needed for this lab.

### Bucket name is already taken

S3 bucket names must be globally unique. Change the lpandit-tf-day03 prefix in local.bucket_name to a unique lowercase prefix. Review the plan before applying again.

### terraform state show says the address was not found

Check the exact address from:

~~~bash
terraform state list
~~~

Use the address shown there with terraform state show.

### Plan proposes destroying or replacing the bucket after the rename

Do not apply. Verify that:

- Both resource labels changed from state_lab to practice.
- References in the public access block and outputs use the new label.
- Both terraform state mv commands completed successfully.

Then run terraform state list and review the plan again.

### Destroy says the bucket is not empty

This lab does not upload objects. If you uploaded any during extra practice, remove all objects and object versions before destroying the bucket.

## Verification Checklist

- [ ] terraform init, terraform fmt, and terraform validate succeed.
- [ ] terraform apply creates the bucket and public access block.
- [ ] terraform state list shows the initial resource addresses.
- [ ] terraform state show displays the bucket's recorded attributes.
- [ ] The state backup is outside the repository.
- [ ] Both resource addresses are moved to the practice label.
- [ ] terraform plan reports no changes after the move.
- [ ] terraform destroy removes the AWS resources.
- [ ] State files and backups are excluded from Git.

## Interview Questions

### What is Terraform state?

Terraform state records the resources Terraform manages and maps configuration addresses to real infrastructure.

### Why does Terraform need state?

It uses state to identify resources it manages and to calculate proposed changes when comparing configuration with infrastructure.

### What is the difference between a Terraform address and an AWS resource name?

A Terraform address, such as aws_s3_bucket.practice, identifies a resource in Terraform configuration. The AWS bucket name identifies the real bucket in AWS.

### What can happen when a Terraform resource label changes?

Terraform sees a new address. Without a state move or a moved block, it may plan to destroy the old address and create a new resource.

### What does terraform state mv do?

It changes a resource address in Terraform state so Terraform continues managing the same real resource under the new address.

### Should terraform.tfstate be committed to Git?

No. State can contain sensitive information. Exclude state and state backups from Git.

## What I Learned

- Terraform state maps configuration to real infrastructure.
- A Terraform resource label is different from an AWS resource name.
- terraform state list lists tracked addresses.
- terraform state show inspects a resource recorded in state.
- terraform state mv renames a state address without replacing the real resource.
- terraform plan verifies the effect of state changes.
- State and backups must be protected and excluded from Git.

## Git Workflow

From the repository root:

~~~bash
cd /home/lpandit/devops-labs/terraform-aws-30-days
git status
git add day-03-terraform-state/
git commit -m "day-03: practice Terraform state management"
git push
~~~

Commit the Terraform files, README, .gitignore, and .terraform.lock.hcl.

Do not commit:

- terraform.tfstate or terraform.tfstate.*
- *.backup files
- The .terraform/ directory
- AWS credentials, private keys, or secret variable files
