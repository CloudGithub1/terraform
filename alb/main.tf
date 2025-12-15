############################################
# SECURITY GROUP FOR ALB
############################################
resource "aws_security_group" "alb_sg" {
  name        = "${var.tags["Environment"]}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  ##########################################
  # INGRESS RULES
  ##########################################

  # HTTP (80)
  dynamic "ingress" {
    for_each = var.enable_http ? [1] : []
    content {
      description = "Allow HTTP inbound"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidrs
    }
  }

  # HTTPS (443)
  dynamic "ingress" {
    for_each = var.enable_https ? [1] : []
    content {
      description = "Allow HTTPS inbound"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidrs
    }
  }

  ##########################################
  # EGRESS RULE
  ##########################################
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.tags["Environment"]}-alb-sg"
  })
}

############################################
# APPLICATION LOAD BALANCER
############################################
resource "aws_lb" "this" {
  name               = "${var.tags["Environment"]}-alb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = var.public_subnets
  idle_timeout       = 60
  internal           = var.alb_internal # support internal ALB mode

  tags = merge(var.tags, { Name = var.name })
}

############################################
# TARGET GROUP
############################################
resource "aws_lb_target_group" "this" {
  name        = "${var.name}-tg"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip" # For ECS Fargate

  # HEALTH CHECK OPTIONS
  health_check {
    path                = var.health_check_path
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 15
    matcher             = "200"
  }

  tags = merge(var.tags, {
    Name = "${var.name}-tg"
  })
}

############################################
# LISTENERS (HTTP / HTTPS)
############################################

# HTTP Listener (optional)
resource "aws_lb_listener" "http" {
  count = var.enable_http ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}

# HTTPS Listener (optional)
resource "aws_lb_listener" "https" {
  count = var.enable_https ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}
