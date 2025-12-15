TimeService — Terraform + ECS Fargate Deployment

This document explains end-to-end how to deploy the TimeService application on AWS using Terraform, ECS Fargate, and an Application Load Balancer (ALB).

Clone the repository
Configure AWS credentials
Run terraform init / plan / apply
Access the application via the ALB DNS in a browser

Architecture Overview
VPC with 2 public and 2 private subnets
Internet Gateway for public subnets
NAT Gateway for private subnets (outbound internet access)
Application Load Balancer (ALB) in public subnets
ECS Fargate service running in private subnets
CloudWatch Logs for container logs

Traffic flow:
Internet → ALB (public) → ECS Tasks (private) → time-service

Prerequisites
Install the following tools locally:

Git
https://git-scm.com/downloads

AWS CLI v2
https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

Terraform v1.3+
https://developer.hashicorp.com/terraform/downloads

Docker (optional, only needed if building/pushing the image locally)

Verify installations:

git --version
aws --version
terraform -version
docker --version   # optional

1. AWS Credentials & Profile Setup
You need an AWS IAM user or role with permissions to create:
VPC, Subnets, Route Tables, IGW, NAT Gateway
ECS, ALB (ELBv2)
IAM roles & policies
CloudWatch Logs
Elastic IP

Configure AWS CLI profile (you can run in any way only you need to have to permission to crete the above infra in AWS)
Example profile name: {profile-name}

aws configure --profile {profile-name}

Enter:
AWS Access Key ID
AWS Secret Access Key
Default region: {region}
Output format: json

Verify which AWS account will be used:
aws sts get-caller-identity --profile {profile-name}

This confirms the AWS Account ID where Terraform will create resources.

2. Clone the Repository (use below url its a public one)
git clone https://github.com/CloudGithub1/simple-timeservice.git

cd terraform/

3. Provider Configuration
Open provider.tf and ensure it uses your AWS profile:

provider "aws" {
  region  = var.region
  profile = "profile-name" 
}


Terraform will deploy everything into the AWS account linked to this profile.

4. Configure Variables

Review and update terraform.tfvars if needed.

Example:
#Genral
project_name = "time-service"
profile = "profile-name"
region = "us-east-2"
container_image = "clouddockerhub1/time-service:v1.0"

#INFRASRTUCTURE
vpc_cidr = "10.1.0.0/16"
public_subnet_count  = 2
private_subnet_count = 2
container_port = 8080
enable_nat_gateway = true
enable_http  = true
allowed_cidrs = ["0.0.0.0/0"]
cpu    = 256
memory = 512
desired_count = 1
enable_cloudwatch_logs = true

acm_certificate_arn = ""
enable_https = false

#Tags
environment_vars = {
  APP_ENV = "dev"
  VERSION = "v1.0"
}
tags = {
  Environment = "dev"
  Project     = "time-service"
  Owner       = "DevOps-team"
}


5. Initialize Terraform

From the terraform/ directory:
terraform init

This downloads providers and prepares the working directory.

6. Review the Plan
terraform plan 

You should see resources to be created, such as:
VPC, subnets, route tables
NAT Gateway & Elastic IP
ALB + target group
ECS cluster, task definition, service
CloudWatch log group

7. Apply (Create Infrastructure)
terraform apply 


Type yes when prompted.

After completion, Terraform outputs values such as:
load_balancer_dns
ecs_cluster_id
ecs_service_name
vpc_id
public_subnets
private_subnets

8. Verify ECS & Logs
ECS

AWS Console → ECS → Clusters
Open the cluster (e.g. dev-cluster)
Service status should become STABLE
Tasks should be RUNNING
Logs
AWS Console → CloudWatch → Log groups
Look for:
/ecs/time-service
Open a log stream to see application logs.

9. Test the Application (ALB)

Get the ALB DNS name:
terraform output load_balancer_dns

Open in browser:
http://<ALB-DNS-NAME>/


Expected response:

{
  "timestamp": "2025-12-12T14:00:00Z",
  "ip": "x.x.x.x"
}

Or using curl:
curl http://<ALB-DNS-NAME>/


11. Cleanup (Destroy Infrastructure)

To delete everything created by Terraform:

terraform destroy 

Confirm with yes.

Notes

Terraform backend is local for simplicity.
For team usage, use an S3 backend with DynamoDB locking.

HTTPS is optional. If enabling HTTPS:

Set enable_https = true
Provide a valid acm_certificate_arn



################

(Optional) Migrate Terraform State from Local Backend to S3

When should you do this?

Multiple engineers will run Terraform,You want shared state,You want safer infrastructure changes,You want remote state storage.

For real environments, S3 backend is recommended.

Step 1 — Create S3 Bucket for Terraform State (One-time)

You can create it using AWS CLI:

Step 3 — Update Terraform Backend Configuration

Edit (or create) terraform/backend.tf and replace the local backend with S3:

terraform {
  backend "s3" {
    bucket         = "bucket-name"
    key            = "dev/terraform.tfstate"
    region         = "region"
    encrypt        = true
  }
}


Important:

The S3 bucket must already exist

Step 4 — Re-initialize Terraform and Migrate State

Run the following from the terraform/ directory:

terraform init -migrate-state

Terraform will ask:

Do you want to migrate the existing state to the new backend?

Type:
yes


Terraform will:

Upload terraform.tfstate to S3

Start using S3 as the backend

Keep the infrastructure unchanged

Step 5 — Verify State is in S3

Now Terraform is using remote state.

Step 6 — Confirm Terraform Still Works

Run:

terraform plan

Expected result:

No changes. Infrastructure is up-to-date.


Run:

terraform init -reconfigure

Summary — Local → S3 Migration
Step	Action
1	Create S3 bucket
2	Update backend to S3
3	Run terraform init -migrate-state
4	Verify state in S3
5	Continue using Terraform normally
Recommendation
