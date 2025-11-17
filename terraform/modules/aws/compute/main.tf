# AWS Compute Module - EC2 instances and load balancers

resource "aws_security_group" "compute" {
  name_prefix = "${var.project_name}-compute-"
  description = "Security group for compute resources"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-compute-sg-${var.environment}"
    }
  )
}

# IAM Role for EC2 instances
resource "aws_iam_role" "ec2_role" {
  name_prefix = "${var.project_name}-ec2-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name_prefix = "${var.project_name}-ec2-profile-"
  role        = aws_iam_role.ec2_role.name
}

# IAM policy for CloudWatch logs and SSM
resource "aws_iam_role_policy" "ec2_policy" {
  name_prefix = "${var.project_name}-ec2-policy-"
  role        = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "ssm:UpdateInstanceInformation",
          "ssmmessages:AcknowledgeMessage",
          "ssmmessages:GetEndpoint",
          "ssmmessages:GetMessages"
        ]
        Resource = "*"
      }
    ]
  })
}

# Application Load Balancer
resource "aws_lb" "main" {
  count           = var.enable_load_balancer ? 1 : 0
  name_prefix     = "cw"
  internal        = false
  load_balancer_type = "application"
  security_groups = [aws_security_group.compute.id]
  subnets         = var.public_subnet_ids

  enable_deletion_protection = false

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-alb-${var.environment}"
    }
  )
}

resource "aws_lb_target_group" "main" {
  count            = var.enable_load_balancer ? 1 : 0
  name_prefix      = "cw"
  port             = 80
  protocol         = "HTTP"
  vpc_id           = var.vpc_id
  target_type      = "instance"
  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    interval            = 30
    path                = "/"
    matcher             = "200"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-tg-${var.environment}"
    }
  )
}

resource "aws_lb_listener" "main" {
  count            = var.enable_load_balancer ? 1 : 0
  load_balancer_arn = aws_lb.main[0].arn
  port             = 80
  protocol         = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main[0].arn
  }
}

# EC2 Instances
resource "aws_instance" "main" {
  count                    = var.instance_count
  ami                      = data.aws_ami.amazon_linux.id
  instance_type            = var.instance_type
  subnet_id                = var.private_subnet_ids[count.index % length(var.private_subnet_ids)]
  vpc_security_group_ids   = [aws_security_group.compute.id]
  iam_instance_profile     = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = false

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    delete_on_termination = true
    encrypted             = true
  }

  user_data = var.user_data

  monitoring = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-instance-${count.index + 1}-${var.environment}"
    }
  )

  depends_on = [aws_iam_role_policy.ec2_policy]
}

# Register instances with target group
resource "aws_lb_target_group_attachment" "main" {
  count            = var.enable_load_balancer ? var.instance_count : 0
  target_group_arn = aws_lb_target_group.main[0].arn
  target_id        = aws_instance.main[count.index].id
  port             = 80
}

# Data source for latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}
