###############################
# General Project Variables
###############################

variable "project_name" {
  description = "Base name for all resources"
  default     = "time-service"
}

variable "profile" {
  description = "profile name through which AWS resources will be managed"
  default     = "profile"
}
variable "region" {
  description = "AWS region to deploy"
  default     = "us-east-1"
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "time-service"
    Owner       = "cloud-team"
  }
}

###############################
# VPC Variables
###############################

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_count" {
  description = "Number of public subnets"
  default     = 2
}

variable "private_subnet_count" {
  description = "Number of private subnets"
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  default     = true
}

###############################
# ALB Variables
###############################

variable "container_port" {
  description = "Port the container listens on"
  default     = 8080
}

variable "enable_http" {
  description = "Enable HTTP listener (port 80)"
  default     = true
}

variable "enable_https" {
  description = "Enable HTTPS listener (port 443)"
  default     = false
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  default     = ""
}

variable "allowed_cidrs" {
  description = "CIDR blocks allowed to reach ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "alb_internal" {
  description = "Create internal (private) ALB"
  default     = false
}

###############################
# ECS Variables
###############################

variable "container_image" {
  description = "Image to deploy in ECS"
  default     = "clouddockerhub1/time-service:v1.0"
}

variable "enable_alb" {
  description = "If true, ECS will attach service to ALB"
  default     = true
}

variable "cpu" {
  description = "Fargate task CPU units"
  default     = 256
}

variable "memory" {
  description = "Fargate task memory (MiB)"
  default     = 512
}

variable "desired_count" {
  description = "Number of desired ECS tasks"
  default     = 1
}

variable "enable_cloudwatch_logs" {
  description = "Send ECS logs to CloudWatch"
  default     = true
}

variable "environment_vars" {
  description = "Environment variables passed to container"
  type        = map(string)
  default     = {}
}
