# Day 04: Remote Terraform State in Amazon S3

## Objective

Move Terraform state from the local machine to an S3 backend. Enable S3 bucket
versioning and native Terraform state locking.

## What This Lab Builds

This lab uses two S3 buckets for different purposes:

1. **State bucket** — stores the Terraform state file and lockfile. It is
   created first with AWS CLI and kept for future labs.
2. **Lab bucket** — a normal S3 resource managed by Terraform. It is created
   with local state, migrated to remote state, and destroyed at the end.

## Prerequisites

- Day 01 completed and AWS CLI credentials configured
- Terraform 1.10 or newer
- AWS CLI installed
- AWS permissions to create and configure S3 buckets
- AWS permissions for the S3 backend to list, read, write, and lock its state

Check your Terraform version:

```bash
terraform version
```

Check the AWS identity:

```bash
aws sts get-caller-identity
```

## Concepts

### Local state

By default, Terraform writes state to a local `terraform.tfstate` file in the
working directory. This can be inconvenient when collaborating because other
users do not automatically have the latest state.

### Remote state

A remote backend stores Terraform state outside the local project. In this
lab, the S3 backend stores the state as an S3 object. Team members using the
same backend can work from the same state location.

### State locking

Terraform uses a lock to prevent simultaneous operations from modifying the
same state. This lab enables native S3 lockfiles with `use_lockfile = true`.

Locking is automatic when supported by the backend. Do not disable locking
with `-lock=false` during normal work.

### S3 versioning

S3 bucket versioning keeps prior versions of the state object. It can help
recover from accidental changes or deletions. HashiCorp recommends enabling
versioning on an S3 bucket used for Terraform state.

### Why create the state bucket first?

Terraform needs a working backend before it can save state there. The backend
bucket is therefore bootstrapped separately before Terraform migrates state
into it. Do not try to create the backend bucket using the same state that
depends on that bucket.

### Backend configuration

Backend settings are configured when Terraform initializes. Backend blocks
cannot use normal Terraform variables, so this lab supplies the bucket name
through a separate `backend.hcl` file.

Do not put AWS access keys or secret keys in `backend.hcl`.

## Step 1: Check the Current AWS Account

```bash
aws sts get-caller-identity
```

Create shell variables for the account ID and state bucket name:

```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
STATE_BUCKET="lpandit-tfstate-${ACCOUNT_ID}-ap-south-1"
echo "$STATE_BUCKET"
```

Note the bucket name printed by `echo`. You will use it in `backend.hcl`.

## Step 2: Create the State Bucket

Create the bucket in `ap-south-1`:

```bash
aws s3api create-bucket \
  --bucket "$STATE_BUCKET" \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1
```

If AWS says the bucket already exists and is owned by your account, verify it
is the intended lab state bucket and continue. Do not use a bucket you do not
own.

Block public access:

```bash
aws s3api put-public-access-block \
  --bucket "$STATE_BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

Enable versioning:

```bash
aws s3api put-bucket-versioning \
  --bucket "$STATE_BUCKET" \
  --versioning-configuration Status=Enabled
```

Enable default encryption:

```bash
aws s3api put-bucket-encryption \
  --bucket "$STATE_BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

Verify versioning:

```bash
aws s3api get-bucket-versioning --bucket "$STATE_BUCKET"
```

The output should show `Enabled`.

## Step 3: Create the Lab Resource with Local State

Initialize, format, and validate the project:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
```

Review the plan. It should create only the Day 4 lab bucket and its public
access block.

Apply the configuration:

```bash
terraform apply
```

Review the plan and type `yes` to confirm.

At this point Terraform state is local. Confirm the state file exists:

```bash
ls -l terraform.tfstate
```

Make a temporary backup outside the repository before migrating:

```bash
cp terraform.tfstate /tmp/day-04-local-state-backup.json
```

Do not commit this backup to Git or share its contents.

## Step 4: Configure the S3 Backend

Add an S3 backend block inside the existing `terraform` block in `main.tf`:

```hcl
backend "s3" {}
```

For example, the top of `main.tf` should now look like this:

```hcl
terraform {
  required_version = ">= 1.10.0"

  backend "s3" {}

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

Create `backend.hcl`. Replace `ACCOUNT_ID` with the 12-digit account ID from
Step 1:

```hcl
bucket       = "lpandit-tfstate-ACCOUNT_ID-ap-south-1"
key          = "day-04/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true
```

For example, if the account ID were `123456789012`, the bucket value would be:

```hcl
bucket = "lpandit-tfstate-123456789012-ap-south-1"
```

The account ID shown above is only an example. Use your own bucket name.

## Step 5: Migrate Local State to S3

Run:

```bash
terraform init -migrate-state -backend-config=backend.hcl
```

Terraform will detect the existing local state and ask to copy it to the
configured S3 backend. Review the prompt and confirm the migration.

After successful migration, run:

```bash
terraform state list
terraform plan
```

The state list should still show the lab bucket and public access block.
The plan should show no changes.

## Step 6: Verify Remote State

List the remote state object:

```bash
aws s3 ls "s3://${STATE_BUCKET}/day-04/"
```

The output should include:

```text
terraform.tfstate
```

The lockfile is temporary. It appears while Terraform is performing a
state-writing operation and is removed after the lock is released.

Verify versioning is enabled on the backend bucket:

```bash
aws s3api get-bucket-versioning --bucket "$STATE_BUCKET"
```

## Cleanup

Destroy the lab bucket using the remote backend:

```bash
terraform destroy
```

Review the destroy plan and type `yes` to confirm.

The **lab bucket** is removed. Keep the **state bucket** so it can be reused
for future Terraform labs. Each lab should use a different state key, such as
`day-05/terraform.tfstate`.

Do not delete the state bucket while Terraform is configured to use it.

## Troubleshooting

### Terraform version is too old

This lab uses native S3 lockfiles and requires Terraform 1.10 or newer. Upgrade
Terraform, then check again:

```bash
terraform version
```

### `AccessDenied`

Check the active identity:

```bash
aws sts get-caller-identity
```

The identity needs permission to create/configure the state bucket and to read,
write, and lock the state object. Ask the AWS administrator for the required
least-privilege permissions.

### Bucket name already exists

S3 bucket names are globally unique. Confirm the bucket belongs to your AWS
account. If it does not, choose a different prefix in `STATE_BUCKET` and use
that same name in `backend.hcl`.

### Terraform says backend configuration changed

Run `terraform init` again with the backend configuration file:

```bash
terraform init -migrate-state -backend-config=backend.hcl
```

### Plan proposes recreating the lab bucket after migration

Do not apply. Confirm that state migration completed and that `terraform state
list` shows the expected resources. The migration should move the existing
state, not create a second bucket.

## Verification Checklist

- [ ] Terraform version is 1.10 or newer.
- [ ] State bucket has public access blocked.
- [ ] State bucket versioning is enabled.
- [ ] Day 4 lab bucket was first created with local state.
- [ ] `terraform init -migrate-state` completed successfully.
- [ ] `terraform state list` shows the lab resources after migration.
- [ ] `terraform plan` reports no changes after migration.
- [ ] The state object is visible under `day-04/` in the S3 state bucket.
- [ ] `terraform destroy` removes the lab bucket.
- [ ] The state bucket is kept for reuse.

## Interview Questions

### What is a remote backend?

A remote backend stores Terraform state in a shared remote location, such as
Amazon S3, instead of only on a developer's local machine.

### Why use remote state with a team?

It gives team members a shared state location and helps them work against the
same infrastructure record.

### What does state locking prevent?

Locking prevents multiple Terraform operations from writing to the same state
at the same time, which could otherwise cause state conflicts.

### Why enable S3 versioning for Terraform state?

Versioning keeps earlier versions of the state object, which can help recover
from accidental changes or deletion.

### Why must the state bucket exist before Terraform initializes this backend?

Terraform needs the backend storage to exist before it can read or write state
there. The backend bucket must be bootstrapped separately.

### What does `terraform init -migrate-state` do?

It reinitializes Terraform with the new backend and offers to copy existing
local state to that backend.

## What I Learned

- Local and remote Terraform state
- S3 backend configuration
- S3 versioning and public access protection
- Native S3 state locking
- Migrating local state to a remote backend
- Why backend buckets must be created before initialization
- Why state files must not be committed to Git
