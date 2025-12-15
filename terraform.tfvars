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
