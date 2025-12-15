variable "name" {
  description = "Base name of ALB resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnets" {
  description = "List of public subnets where ALB will be deployed"
  type        = list(string)
}

variable "container_port" {
  description = "Port ECS containers listen on"
  type        = number
}

variable "health_check_path" {
  description = "Health check endpoint path"
  type        = string
  default     = "/"
}

variable "allowed_cidrs" {
  description = "CIDR blocks allowed to access ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_http" {
  description = "Enable HTTP listener (port 80)"
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Enable HTTPS listener (port 443)"
  type        = bool
  default     = false
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = ""
}

variable "alb_internal" {
  description = "Set to true to create an internal ALB (private access only)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
