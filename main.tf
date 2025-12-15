########################################################
# ROOT MODULE - Infrastructure Orchestration
########################################################

module "vpc" {
  source = "./vpc"

  name                 = var.project_name
  cidr                 = var.vpc_cidr
  public_subnet_count  = var.public_subnet_count
  private_subnet_count = var.private_subnet_count
  enable_nat_gateway   = var.enable_nat_gateway
  tags                 = var.tags
}

module "alb" {
  source = "./alb"

  name            = "${var.project_name}-alb"
  vpc_id          = module.vpc.vpc_id
  public_subnets  = module.vpc.public_subnets
  container_port  = var.container_port

  enable_http         = var.enable_http
  enable_https        = var.enable_https
  acm_certificate_arn = var.acm_certificate_arn
  allowed_cidrs       = var.allowed_cidrs
  alb_internal        = var.alb_internal
  tags                = var.tags
}

module "ecs" {
  source = "./ecs"

  name               = var.project_name
  vpc_id             = module.vpc.vpc_id
  private_subnets    = module.vpc.private_subnets
  container_image    = var.container_image
  container_port     = var.container_port
  alb_sg_id          = module.alb.alb_sg_id
  target_group_arn   = module.alb.target_group_arn
  enable_alb         = var.enable_alb

  region             = var.region
  cpu                = var.cpu
  memory             = var.memory
  desired_count      = var.desired_count
  enable_cloudwatch_logs = var.enable_cloudwatch_logs
  environment            = var.environment_vars
  tags                   = var.tags
}
