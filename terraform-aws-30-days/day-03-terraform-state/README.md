# Day 03: Terraform State Basics

## Overview

Terraform **state** woh record hai jisse Terraform apni configuration ko real AWS resources se match karta hai.

Is lab mein hum:

1. Terraform se S3 bucket banayenge.
2. Terraform state mein us bucket ko inspect karenge.
3. Resource ka Terraform address rename karenge.
4. Check karenge ki rename se AWS bucket replace na ho.
5. Lab ke resources destroy karenge.

> Yeh lab AWS mein S3 bucket create karta hai. Lab complete hone par cleanup zaroor karein.

## Learning Objectives

Lab complete karne ke baad aap:

- Terraform state ka purpose samjha paayenge.
- Terraform resource address aur AWS resource name ka difference bata paayenge.
- `terraform state list` aur `terraform state show` use kar paayenge.
- `terraform state mv` se resource address safely rename kar paayenge.
- `terraform plan` se verify kar paayenge ki rename AWS resource ko replace nahi karega.
- Samajh paayenge ki state file ko Git mein commit kyun nahi karna chahiye.

## Prerequisites

- Day 01: Terraform install aur AWS access setup complete
- Terraform CLI aur AWS CLI installed
- AWS credentials configured
- AWS identity ke paas S3 bucket create, configure, read aur delete karne ki permission
- Git repository available

Pehle verify karein ki AWS CLI intended account use kar rahi hai:

```bash
aws sts get-caller-identity
```

Output mein account ID check karein. Agar yeh expected account nahi hai, lab shuru karne se pehle apna AWS profile check karein.

## Files in This Lab

```text
day-03-terraform-state/
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
├── .gitignore
└── .terraform.lock.hcl
```

| File | Purpose |
|---|---|
| `main.tf` | AWS provider, S3 bucket aur public access block define karta hai |
| `variables.tf` | AWS region define karta hai |
| `outputs.tf` | Bucket name aur ARN dikhata hai |
| `.gitignore` | Local state aur Terraform working files ko Git se exclude karta hai |
| `.terraform.lock.hcl` | Selected provider versions record karta hai; ise Git mein commit karein |

## Architecture

```text
Terraform configuration (.tf files)
                 |
                 v
       Terraform AWS provider
                 |
                 v
             AWS account
                 |
                 v
         S3 bucket + public access block

Terraform state file records the resources managed by this configuration.
```

## Important Concepts

### 1. Terraform configuration

`.tf` files mein hum desired infrastructure define karte hain. Is lab mein configuration kehti hai ki AWS mein ek S3 bucket aur uska public access block hona chahiye.

### 2. Terraform state

Terraform state Terraform ka record hai. Yeh batata hai ki configuration mein defined resources kaun se real AWS resources se connected hain.

Terraform state ki madad se Terraform:

- Existing resources ko identify karta hai.
- Configuration aur current infrastructure compare karta hai.
- `plan` mein batata hai ki kya create, update, ya delete hoga.

### 3. Resource address aur AWS resource name

Terraform address Terraform configuration ke andar resource ko identify karta hai:

```text
aws_s3_bucket.state_lab
```

Ismein:

- `aws_s3_bucket` resource type hai.
- `state_lab` Terraform resource label hai.

AWS bucket ka naam alag hota hai, jaise:

```text
lpandit-tf-day03-123456789012-ap-south-1
```

Terraform label badalne se AWS bucket ka naam apne aap nahi badalta. Lekin Terraform state ko batana padta hai ki purana aur naya address usi resource ko refer karte hain.

### 4. Local state

Default configuration mein Terraform state ko current lab directory mein `terraform.tfstate` naam ki file mein rakhta hai.

Yeh file:

- Terraform ke liye important hai.
- Sensitive resource details rakh sakti hai.
- Manually edit nahi karni chahiye.
- Git mein commit nahi karni chahiye.

Is lab mein local state sirf learning ke liye use ho rahi hai. Team environments mein state ko secure remote backend mein rakhna common practice hai.

### 5. Terraform state aur AWS resource

State file Terraform ka record hai; AWS bucket real infrastructure hai. State file ko delete karne se bucket AWS se delete nahi hota. Isliye state ko carefully protect karein.

## Lab Workflow

Lab folder mein jaayein:

```bash
cd /home/lpandit/devops-labs/terraform-aws-30-days/day-03-terraform-state
```

### Step 1: Initialize Terraform

```bash
terraform init
```

Yeh working directory prepare karta hai aur required AWS provider download karta hai.

### Step 2: Format aur validate karein

```bash
terraform fmt
terraform validate
```

- `terraform fmt` Terraform files ko standard format mein rakhta hai.
- `terraform validate` configuration mein syntax aur consistency errors check karta hai.

### Step 3: Plan review karein

```bash
terraform plan
```

Plan ko dhyan se padhein. Is lab mein bucket aur public access block create hone chahiye. Koi unrelated resource dikhe, toh apply se pehle configuration check karein.

### Step 4: Resources create karein

```bash
terraform apply
```

Terraform plan dikhayega aur confirmation maangega. Plan sahi lage tabhi `yes` type karein.

## State Inspect Karna

### Terraform ke tracked resources list karein

```bash
terraform state list
```

Output mein is tarah ke addresses hone chahiye:

```text
data.aws_caller_identity.current
aws_s3_bucket.state_lab
aws_s3_bucket_public_access_block.state_lab
```

### S3 bucket ka state detail dekhein

```bash
terraform state show aws_s3_bucket.state_lab
```

Yahan Terraform dwara record kiye gaye bucket ke attributes dikhenge.

> `terraform.tfstate` ko dekhne ya share karne se pehle privacy ka dhyan rakhein. State file ko edit na karein aur uska content public na karein.

## Terraform Resource Address Safely Rename Karna

Is step mein `state_lab` Terraform label ko `practice` naam denge. AWS bucket ka naam change nahi hoga.

### Step 1: Configuration references rename karein

```bash
sed -i 's/state_lab/practice/g' main.tf outputs.tf
```

Format aur validate karein:

```bash
terraform fmt
terraform validate
```

### Step 2: State mein dono resource addresses move karein

```bash
terraform state mv aws_s3_bucket.state_lab aws_s3_bucket.practice
terraform state mv aws_s3_bucket_public_access_block.state_lab aws_s3_bucket_public_access_block.practice
```

`terraform state mv` Terraform ke state record mein purana address naye address se replace karta hai. Isse Terraform ko pata chalta hai ki resource wahi existing AWS resource hai.

### Step 3: Naye addresses check karein

```bash
terraform state list
```

Ab output mein yeh addresses hone chahiye:

```text
data.aws_caller_identity.current
aws_s3_bucket.practice
aws_s3_bucket_public_access_block.practice
```

Phir plan chalayein:

```bash
terraform plan
```

Expected result: **No changes**. Plan mein bucket ko destroy ya replace karne ka proposal nahi aana chahiye.

Agar plan bucket replacement dikhaye, apply na karein. Resource addresses aur `terraform state mv` commands dobara check karein.

## AWS Mein Bucket Verify Karna

Terraform se bucket name dekhein:

```bash
terraform output -raw bucket_name
```

Bucket public access settings verify karein:

```bash
aws s3api get-public-access-block \
  --bucket "$(terraform output -raw bucket_name)"
```

Expected result mein chaaron settings `true` honi chahiye:

- `BlockPublicAcls`
- `IgnorePublicAcls`
- `BlockPublicPolicy`
- `RestrictPublicBuckets`

## Cleanup

Lab complete hone par resources destroy karein:

```bash
terraform destroy
```

Destroy plan review karein. Agar expected lab resources hi delete ho rahe hain, `yes` type karein.

Uske baad check karein:

```bash
terraform state list
```

AWS bucket bhi delete ho chuka hai, yeh check karne ke liye:

```bash
aws s3api head-bucket \
  --bucket "BUCKET_NAME_HERE"
```

`BUCKET_NAME_HERE` ko `terraform output -raw bucket_name` se mile actual naam se replace karein. Bucket delete ho chuka ho toh command successful bucket details nahi dikhayegi.

## Troubleshooting

### `AccessDenied`

AWS identity ko S3 operation ki permission nahi ho sakti.

```bash
aws sts get-caller-identity
```

Active AWS identity verify karein aur administrator se lab ke liye required permissions maangein.

### `BucketAlreadyExists` ya bucket name conflict

S3 bucket names globally unique hote hain. `main.tf` ke `bucket_name` prefix ko apne unique naam se badlein. Phir:

```bash
terraform plan
terraform apply
```

### Rename ke baad Terraform bucket replacement dikhata hai

Apply na karein. Verify karein ki:

- `main.tf` aur `outputs.tf` mein resource labels `practice` ho gaye hain.
- Dono `terraform state mv` commands successful hui hain.
- `terraform state list` mein naye addresses dikh rahe hain.

### `terraform destroy` ke waqt bucket empty nahi hai

Is lab mein objects upload nahi hote. Agar extra practice mein objects upload kiye hain, bucket delete karne se pehle objects aur unke versions remove karein.

## Verification Checklist

- [ ] `terraform init` successful hai.
- [ ] `terraform validate` successful hai.
- [ ] `terraform apply` S3 bucket aur public access block create karta hai.
- [ ] `terraform state list` Terraform addresses dikhata hai.
- [ ] `terraform state show` bucket ki recorded details dikhata hai.
- [ ] Rename ke baad state mein `practice` addresses hain.
- [ ] Rename ke baad `terraform plan` bucket replacement propose nahi karta.
- [ ] `terraform destroy` lab resources remove karta hai.
- [ ] State files Git mein add nahi hui hain.

## What I Learned

- Terraform state configuration ko real AWS resources se map karta hai.
- Terraform address aur AWS resource name alag cheezein hain.
- `terraform state list` state mein tracked addresses dikhata hai.
- `terraform state show` ek tracked resource ki details dikhata hai.
- `terraform state mv` resource ka Terraform address safely change karta hai.
- Terraform state file ko protect karna aur Git se exclude karna zaroori hai.

## Interview Questions

### Terraform state kya hai?

Terraform state managed infrastructure ka record hai. Terraform isse configuration ko real resources se map karne aur proposed changes calculate karne ke liye use karta hai.

### Terraform ko state ki zaroorat kyun hoti hai?

State ke bina Terraform ko reliably pata nahi chalega ki configuration ka kaunsa resource AWS ke kis real resource se connected hai.

### Resource label aur AWS bucket name mein kya difference hai?

Resource label Terraform address ka hissa hai, jaise `aws_s3_bucket.practice`. AWS bucket name real S3 bucket ko identify karta hai. Dono alag values hain.

### Terraform resource label change karne par kya risk hai?

Terraform naye label ko naya resource samajh sakta hai aur old resource destroy karke naya create karne ka plan bana sakta hai.

### `terraform state mv` kya karta hai?

Yeh Terraform state mein resource ka address move karta hai, bina real AWS resource ko recreate kiye. Iske baad `terraform plan` se change verify karna chahiye.

### Kya `terraform.tfstate` Git mein commit karna chahiye?

Nahi. State file mein sensitive information ho sakti hai. Isse `.gitignore` mein exclude karein aur secure storage use karein.

## Git Safety

Commit se pehle files check karein:

```bash
git status
```

Git mein yeh files commit karein:

- Terraform `.tf` configuration files
- `README.md`
- `.gitignore`
- `.terraform.lock.hcl`

Git mein yeh kabhi commit na karein:

- `terraform.tfstate` ya `terraform.tfstate.*`
- `.terraform/` directory
- AWS access keys ya secret keys
- Private keys
- Secret values wali `.tfvars` files
