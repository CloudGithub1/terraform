variable "name" {}
variable "vpc_id" {}
variable "private_subnets" { type = list(string) }
variable "container_image" {}
variable "container_port" { default = 8080 }
variable "alb_sg_id" { default = 8080 }
variable "target_group_arn" { default = "" }
variable "enable_alb" { default = true }

variable "region" {}
variable "cpu" {}
variable "memory" {}
variable "desired_count" {}

variable "environment" {
  type    = map(string)
  default = {}
}

variable "enable_cloudwatch_logs" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
