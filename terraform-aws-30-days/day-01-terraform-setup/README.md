# Day 01: Terraform Setup on AlmaLinux

## Objective

Install Terraform on AlmaLinux, configure AWS access, initialize the AWS
provider, and use Terraform to read the AWS caller identity and available
Availability Zones.

This is a read-only AWS lab. It does not create an EC2 instance, S3 bucket, or
other billable AWS infrastructure.

## What You Will Learn

- What Terraform and the AWS provider do
- How to check Terraform and AWS CLI installations
- How Terraform gets AWS credentials
- How to configure a region using a Terraform variable
- How Terraform data sources read information from AWS
- How to use `init`, `fmt`, `validate`, `plan`, and `apply`
- How to protect credentials and Terraform state in Git

## Prerequisites

- AlmaLinux machine with internet access
- Root access or an administrator who can install software
- AWS account
- An AWS identity that can access AWS from the command line
- Git repository for the 30-day lab

## Project Structure

```text
day-01-terraform-setup/
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
├── .gitignore
└── .terraform.lock.hcl
```

| File | Purpose |
|---|---|
| `main.tf` | Defines the Terraform version, AWS provider, and AWS data sources |
| `variables.tf` | Defines the AWS region variable |
| `outputs.tf` | Displays the AWS identity and available Availability Zones |
| `.gitignore` | Prevents local Terraform files and secrets from being committed |
| `.terraform.lock.hcl` | Records provider versions and checksums; commit this file |

## Step 1: Check Whether Terraform Is Installed

Run this as your normal Linux user:

```bash
terraform -version
```

If Terraform is already installed, note the version and continue to Step 2.

### Install Terraform if it is not installed

Installing system packages requires root or administrator access. If you have
the root password:

```bash
su -
```

If you see `lpandit is not in the sudoers file`, your user does not have sudo
permission. This is an access-permission issue. Use the root password with
`su -`, or ask the machine administrator to install Terraform.

> **Security note checked on December 14, 2026:** HashiCorp's security bulletin
> says to pause automated Terraform and provider upgrades while its
> investigation continues. If Terraform is already installed, continue using
> the installed version and do not run an automatic upgrade. Before a fresh
> installation, check HashiCorp's current security bulletin and installation
> guidance. [HashiCorp security bulletin](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems-updated-december-11-2026/78844/1)

When HashiCorp's current guidance permits installation, the RHEL-compatible
repository installation steps are:

```bash
dnf install -y dnf-plugins-core
dnf config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
dnf install -y terraform
terraform -version
```

Leave the root shell and return to your normal user:

```bash
exit
```

Run Terraform commands as your normal user. Do not switch to root for the lab
commands.

## Step 2: Check or Install AWS CLI

Check whether AWS CLI is installed:

```bash
aws --version
```

If it is not installed, use the official AWS CLI Linux installation guide.
AWS provides a per-user installer, so system-wide sudo access is not always
needed:

```bash
curl -fsSL https://awscli.amazonaws.com/v2/install.sh | bash
```

Then check again:

```bash
aws --version
```

AWS CLI installation guide:
[Install or update the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

## Step 3: Configure AWS Credentials

Terraform's AWS provider needs an AWS identity. The provider can use temporary
credentials, an attached IAM role, or an AWS CLI profile.

For a human user, temporary credentials through IAM Identity Center are
preferred where available. AWS recommends temporary credentials and
least-privilege permissions. [AWS IAM best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

### Option A: IAM Identity Center (SSO)

If your AWS account administrator has set up IAM Identity Center, configure a
profile:

```bash
aws configure sso
```

Follow the prompts, then sign in:

```bash
aws sso login
```

Use the profile you configured when running AWS CLI commands. Terraform's AWS
provider can use the same profile, for example:

```bash
export AWS_PROFILE=your-profile-name
```

### Option B: Practice IAM user access key

Use this option only if SSO or temporary credentials are not available. Do
not create access keys for the AWS root user. Ask your AWS account
administrator for a limited-permission practice IAM identity.

To create an access key, an authorized administrator can:

1. Sign in to the AWS Console.
2. Open **IAM** and select the practice user.
3. Open **Security credentials**.
4. In **Access keys**, select **Create access key**.
5. Select the command-line use case and finish creating the key.
6. Copy the secret access key to a secure place. AWS will not show the secret
   again later.

Configure the key for your normal Linux user:

```bash
aws configure
```

Enter the values when prompted:

```text
AWS Access Key ID:     [enter the access key ID]
AWS Secret Access Key: [enter the secret access key]
Default region name:   ap-south-1
Default output format: json
```

The values in square brackets are instructions, not literal text to enter.
The terminal may not display characters while you type the secret key; this is
normal.

AWS CLI stores credentials under your Linux user's home directory. Never paste
real keys into this README, Terraform files, Git, screenshots, or chat.

### AWS permissions for this lab

The identity needs permission to describe Availability Zones:

```text
ec2:DescribeAvailabilityZones
```

`sts:GetCallerIdentity` does not require a separate allow permission. If the
AWS identity cannot describe Availability Zones, ask the account administrator
for that specific read permission.

## Step 4: Verify AWS Access

Check which AWS identity is active:

```bash
aws sts get-caller-identity
```

The command should return an account ID, user or role ARN, and user ID.

Make sure the account ID belongs to the AWS account you intend to use for
practice.

## Step 5: Create the Terraform Configuration

Run these commands from the repository's Day 1 folder:

```bash
cd /home/lpandit/devops-labs/terraform-aws-30-days/day-01-terraform-setup
```

### `main.tf`

```hcl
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

data "aws_availability_zones" "available" {
  state = "available"
}
```

### `variables.tf`

```hcl
variable "aws_region" {
  description = "AWS region used by this lab."
  type        = string
  default     = "ap-south-1"
}
```

### `outputs.tf`

```hcl
output "aws_account_id" {
  description = "AWS account ID Terraform authenticated to."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_caller_arn" {
  description = "ARN of the IAM user or role Terraform authenticated as."
  value       = data.aws_caller_identity.current.arn
}

output "availability_zones" {
  description = "Available Availability Zones in the selected region."
  value       = data.aws_availability_zones.available.names
}
```

### `.gitignore`

```gitignore
# Terraform working directory and state
.terraform/
*.tfstate
*.tfstate.*
*.backup
crash.log
crash.*.log

# Variable files may contain sensitive values
*.tfvars
*.tfvars.json

# Terraform override files
override.tf
override.tf.json
*_override.tf
*_override.tf.json

# Editor and operating system files
.vscode/
.idea/
.DS_Store
```

Keep `.terraform.lock.hcl` in Git. It records provider selections and helps
keep provider versions consistent between runs.

## Step 6: Run the Lab

Run these commands from `day-01-terraform-setup/`:

### Initialize Terraform

```bash
terraform init
```

This initializes the working directory and downloads the required AWS
provider. It creates `.terraform/` and `.terraform.lock.hcl`.

### Format the configuration

```bash
terraform fmt
```

This formats Terraform files consistently.

### Validate the configuration

```bash
terraform validate
```

This checks the Terraform configuration for syntax and consistency errors.

### Review the plan

```bash
terraform plan
```

This previews Terraform's actions. This lab reads information from AWS and
does not create AWS infrastructure.

### Apply the configuration

```bash
terraform apply
```

Review the plan. Type `yes` when prompted to confirm.

Terraform should display:

- AWS account ID
- Caller ARN
- Available Availability Zones in `ap-south-1`

## Step 7: Verify the Outputs

Display the account ID:

```bash
terraform output aws_account_id
```

Display the authenticated ARN:

```bash
terraform output aws_caller_arn
```

Display the Availability Zones:

```bash
terraform output availability_zones
```

Compare the account ID with the output from:

```bash
aws sts get-caller-identity
```

The account IDs should match.

## Terraform Concepts in This Lab

### Provider

The AWS provider is a Terraform plugin that lets Terraform communicate with
AWS APIs. The provider configuration selects the AWS region.

### Variable

`aws_region` is an input variable. It keeps the region configurable instead
of repeating a hard-coded value throughout the configuration.

### Data source

A data source reads information from AWS without creating a new resource.

This lab uses:

- `aws_caller_identity` to read the identity Terraform is using
- `aws_availability_zones` to read the available zones in the selected region

### Output

An output displays useful values after Terraform runs. Outputs can also be
used by other Terraform configurations.

### `terraform init`

Initializes the directory, downloads the required provider, and prepares the
working directory.

### `terraform plan`

Shows the changes Terraform would make. It does not apply those changes.

### `terraform apply`

Executes the actions shown in the reviewed plan. In this lab, it reads AWS
information and creates no AWS infrastructure.

### Terraform state

Terraform records information about the configuration and data it reads in
its local state file. State can contain sensitive information, so it must not
be committed to Git.

## Troubleshooting

### `terraform: command not found`

Terraform is not installed or is not available in the shell's `PATH`.

```bash
terraform -version
```

If the command is still not found, ask an administrator to install Terraform
or check the installation directory and `PATH`.

### `aws: command not found`

AWS CLI is not installed or is not available in the shell's `PATH`. Follow
the AWS CLI installation guide in Step 2.

### `lpandit is not in the sudoers file`

The `lpandit` account does not have sudo permission. Use `su -` only if you
have the root password, or ask the machine administrator to install software.

### `No valid credential sources found`

Terraform cannot find AWS credentials. Configure AWS CLI credentials for the
same Linux user who runs Terraform, or sign in to the correct SSO profile:

```bash
aws sts get-caller-identity
```

### `no EC2 IMDS role found`

Terraform tried to check whether the machine has an attached EC2 IAM role.
If you are using a local AlmaLinux machine, configure AWS CLI credentials or
SSO. If you are on EC2, ask the administrator to attach an IAM role with the
required permissions.

### `AccessDenied`

The AWS identity was found but does not have permission for an operation.
For this lab, ask for `ec2:DescribeAvailabilityZones`.

## Cleanup

This lab creates no AWS infrastructure, so there is no AWS resource to
destroy. You do not need to run `terraform destroy`.

The `.terraform/` directory and local state files are generated locally and
are excluded from Git by `.gitignore`.

## Git Workflow

From the repository root:

```bash
cd /home/lpandit/devops-labs/terraform-aws-30-days
git status
git add day-01-terraform-setup/
git commit -m "day-01: configure Terraform and verify AWS access"
git push
```

Before pushing, confirm that the following are **not** staged:

- AWS credentials or secret keys
- `terraform.tfstate` or `terraform.tfstate.*`
- The `.terraform/` directory
- Private keys or secret `.tfvars` files

Commit `.terraform.lock.hcl` so the selected provider version is recorded.

## Interview Questions

### How does Terraform authenticate to AWS?

The AWS provider uses the AWS credential chain. Credentials can come from an
IAM role, temporary SSO credentials, environment variables, or an AWS CLI
profile.

### What does `terraform init` do?

It initializes the working directory and installs the providers required by
the configuration.

### Does `terraform plan` create resources?

No. It previews the changes Terraform would make. `terraform apply` executes
the planned actions.

### What is the difference between a resource and a data source?

A resource creates or manages infrastructure. A data source reads information
about existing infrastructure or from a provider.

### Why should AWS credentials not be stored in Terraform files?

Terraform files are commonly shared and committed to Git. Credentials in
those files could be exposed to anyone who can read the repository.

## Completion Checklist

- [ ] Terraform CLI is installed and its version is recorded.
- [ ] AWS CLI is installed.
- [ ] AWS credentials or SSO are configured for the normal Linux user.
- [ ] `aws sts get-caller-identity` succeeds.
- [ ] `terraform init` succeeds.
- [ ] `terraform fmt` and `terraform validate` succeed.
- [ ] `terraform plan` and `terraform apply` succeed.
- [ ] Terraform outputs show the expected AWS identity and Availability Zones.
- [ ] `.terraform.lock.hcl` is committed.
- [ ] Credentials and Terraform state are excluded from Git.
