# Day 01: Terraform Setup on AlmaLinux

## Objective

Install Terraform on AlmaLinux, configure AWS CLI access, and confirm that
Terraform can use the AWS provider.

## Prerequisites

- AlmaLinux machine with internet access
- AWS account
- AWS CLI configured with an IAM identity
- IAM permissions to read AWS identity and describe availability zones

## What I Built

This lab initializes the Terraform AWS provider and reads the AWS caller
identity and available availability zones. It does not create billable AWS
resources.

## Files

- `main.tf` — provider configuration and AWS data sources
- `variables.tf` — AWS region input
- `outputs.tf` — identity and availability zone outputs
- `.gitignore` — excludes local Terraform files and secrets

## Setup

Install Terraform and AWS CLI on AlmaLinux. Configure AWS CLI using an IAM
role or a locally configured profile. Do not put access keys in Terraform
files or commit them to Git.

Check the active AWS identity:

```bash
aws sts get-caller-identity

Run the Lab
From this directory:
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
Review the outputs, then clean up Terraform's local working files:
terraform destroy
This lab only reads AWS identity and availability zone information, so destroy
does not remove AWS infrastructure.
Verification
- terraform validate completes successfully.
- terraform apply displays the configured AWS account identity.
- Availability zones for the selected region appear in the output.
What I Learned
- Terraform provider configuration
- Input variables and outputs
- AWS CLI credentials are used by the AWS provider
- Difference between Terraform initialization, planning, and applying
Interview Notes
How does Terraform authenticate to AWS?
The AWS provider can use the standard AWS credential chain, including an
instance or IAM role, environment variables, or a local AWS CLI profile.

What does terraform init do?
It initializes the working directory and downloads the required provider
plugins.

Does terraform plan create resources?
No. It previews the changes Terraform would make.
Cleanup
No AWS infrastructure is created by this lab. Remove generated local files
with terraform destroy if needed. Keep the .terraform.lock.hcl file under
version control so provider versions remain reproducible.
