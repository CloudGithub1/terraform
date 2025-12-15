############################################
# SECURITY GROUP FOR ECS TASKS
############################################

resource "aws_security_group" "ecs_sg" {
  name        = "${var.tags["Environment"]}-cluster-ecssg"
  description = "Security group for ECS tasks"
  vpc_id      = var.vpc_id

  # -------------------------
  # INGRESS RULE (Conditional)
  # -------------------------
  dynamic "ingress" {
    for_each = var.enable_alb ? [1] : []   # ingress only when ALB is used
    content {
      description     = "Allow ALB to reach ECS task"
      from_port       = var.container_port
      to_port         = var.container_port
      protocol        = "tcp"
      security_groups = [var.alb_sg_id]
    }
  }

  # For private service: NO ingress rule (fully internal)

  # -------------------------
  # EGRESS RULE
  # -------------------------
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-ecs-sg" })
}

############################################
# ECS CLUSTER
############################################

resource "aws_ecs_cluster" "this" {
  name = "${var.tags["Environment"]}-cluster"

  tags = merge(
    var.tags,
    { Name = "${var.tags["Environment"]}-cluster" }
  )
}

############################################
# ECS TASK DEFINITION
############################################

resource "aws_ecs_task_definition" "this" {
  depends_on = [aws_cloudwatch_log_group.ecs]
  family                   = "${var.name}-taskdef"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory

  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn      = aws_iam_role.ecs_task_execution_role.arn


  container_definitions = jsonencode([
    {
      name      = var.name
      image     = var.container_image
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]

      environment = [
        for key, value in var.environment :
        {
          name  = key
          value = value
        }
      ]

      logConfiguration = var.enable_cloudwatch_logs ? {
        logDriver = "awslogs"
        options = {
          awslogs-group         = "/ecs/${var.name}"
          awslogs-region        = var.region
          awslogs-stream-prefix = "ecs"
        }
      } : null
    }
  ])

  tags = merge(var.tags, { Name = "${var.name}-task-def" })
}

############################################
# ECS SERVICE
############################################

resource "aws_ecs_service" "this" {
  name            = "${var.name}-service"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this.arn
  launch_type     = "FARGATE"

  desired_count = var.desired_count

  # -------------------------
  # LOAD BALANCER MODE (PUBLIC SERVICE)
  # -------------------------
  dynamic "load_balancer" {
    for_each = var.enable_alb ? [1] : []
    content {
      target_group_arn = var.target_group_arn
      container_name   = var.name
      container_port   = var.container_port
    }
  }

  # -------------------------
  # NETWORK SETTINGS
  # -------------------------
  network_configuration {
    subnets          = var.private_subnets
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }

  tags = merge(var.tags, { Name = "${var.name}-service" })
}

############################################

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "${var.tags["Environment"]}-ecs_task_execution_rol"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.name}"
  retention_in_days = 7

  tags = merge(
    var.tags,
    { Name = "${var.name}-logs" }
  )
}
