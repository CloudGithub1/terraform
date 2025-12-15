# TimeService — Terraform + ECS Fargate Deployment

This document explains **end-to-end** how to deploy the **TimeService** application on AWS using **Terraform**, **ECS Fargate**, and an **Application Load Balancer (ALB)**.

By following this guide, a new engineer should be able to:
- Clone the repository
- Configure AWS credentials
- Run `terraform init / plan / apply`
- Access the application via the ALB DNS in a browser

---

## Architecture Overview

- VPC with **2 public** and **2 private** subnets  
- Internet Gateway for public subnets  
- NAT Gateway for private subnets (outbound internet access)  
- Application Load Balancer (ALB) in public subnets  
- ECS Fargate service running in private subnets  
- CloudWatch Logs for container logs  

**Traffic Flow:**
Internet → ALB (public) → ECS Tasks (private) → time-service

---

## Prerequisites

Install the following tools locally:

- **Git**  
  https://git-scm.com/downloads

- **AWS CLI v2**  
  https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

- **Terraform v1.3+**  

  https://developer.hashicorp.com/terraform/downloads
- **Docker** (optional – only if building/pushing image locally)

Verify installation:

```bash
git --version
aws --version
terraform -version
docker --version   # optional

**AWS Credentials & Profile Setup**

You need an AWS IAM user or role with permissions to create:
VPC, Subnets, Route Tables, IGW, NAT Gateway
ECS, ALB (ELBv2)
IAM Roles & Policies
CloudWatch Logs
Elastic IP

**Configure AWS CLI Profile**

Example profile name: profile-name

aws configure --profile profile-name

Enter:
AWS Access Key ID
AWS Secret Access Key
Default region: us-east-1
Output format: json
Verify which AWS account Terraform will use:

aws sts get-caller-identity --profile profile-name

**Clone the Repository**

git clone https://github.com/CloudGithub1/simple-timeservice.git
cd terraform/

**Provider Configuration**
Open provider.tf and ensure it uses your AWS profile:

provider "aws" {
  region  = var.region
  profile = "profile-name"
}
Terraform will deploy resources into the AWS account linked to this profile.

**Configure Variables**

Review and update terraform.tfvars if required.
Example terraform.tfvars

# General
project_name    = "time-service"
profile         = "profile-name"
region          = "us-east-2"
container_image = "clouddockerhub1/time-service:v1.0"

# Infrastructure
vpc_cidr             = "10.1.0.0/16"
public_subnet_count  = 2
private_subnet_count = 2
container_port       = 8080
enable_nat_gateway   = true
enable_http          = true
allowed_cidrs        = ["0.0.0.0/0"]

# ECS
cpu           = 256
memory        = 512
desired_count = 1

# Logging
enable_cloudwatch_logs = true

# HTTPS (optional)
enable_https         = false
acm_certificate_arn  = ""

# Environment Variables
environment_vars = {
  APP_ENV = "dev"
  VERSION = "v1.0"
}

# Tags
tags = {
  Environment = "dev"
  Project     = "time-service"
  Owner       = "DevOps-team"
}


**Initialize Terraform**

From the terraform/ directory: (cd terraform/)

terraform init

**Review the Plan**

terraform plan

Terraform will show resources to be created:
VPC, subnets, route tables
NAT Gateway & Elastic IP
ALB + target group
ECS cluster, task definition, service
CloudWatch log group

**Apply (Create Infrastructure)**

terraform apply

Type yes when prompted.
Terraform outputs will include:
load_balancer_dns
ecs_cluster_id
ecs_service_name
vpc_id
public_subnets
private_subnets


**Test the Application (ALB)**
Get the ALB DNS name:

terraform output load_balancer_dns

**Open in browser:**
http://<ALB-DNS-NAME>/

**Expected response:**

{
  "timestamp": "2025-12-12T14:00:00Z",
  "ip": "x.x.x.x"
}

**Or via curl:**
curl http://<ALB-DNS-NAME>/

**Cleanup (Destroy Infrastructure)**

To delete all resources created by Terraform:

terraform destroy

Confirm with yes.

Notes
Terraform backend is local for simplicity.
For team usage, an S3 backend with DynamoDB locking is recommended.
HTTPS is optional:
Set enable_https = true
Provide a valid acm_certificate_arn

####################
(Optional) Migrate Terraform State from Local Backend to S3
When to use S3 backend

Multiple engineers
Shared state
Safer infrastructure changes

Step 1 — Create S3 Bucket (one-time)
aws s3api create-bucket \
  --bucket bucket-name \
  --region us-east-1

Step 2 — Update backend.tf
terraform {
  backend "s3" {
    bucket  = "var.bucket"
    key     = "dev/terraform.tfstate"
    region  = "var.region"
    encrypt = true
  }
}

Step 3 — Migrate State
terraform init -migrate-state

Type yes when prompted.

Step 4 — Verify
terraform plan

Expected:
No changes. Infrastructure is up-to-date.
