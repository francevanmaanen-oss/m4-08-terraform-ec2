terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}




# Data source for latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]
  
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

data "aws_subnet" "subnet_1" {
  id = "subnet-0a5568668de7b7bba"
}

data "aws_subnet" "subnet_2" {
  id = "subnet-0e415a6b39817b9ce"
}



# Security Group Module

# Web Server Security Group
resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "Web server security group"

vpc_id = data.aws_subnet.subnet_1.vpc_id

  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# App server security group
resource "aws_security_group" "app" {
  name        = "${var.project_name}-app-sg"
  description = "Application server security group"

vpc_id = data.aws_subnet.subnet_1.vpc_id

  ingress {
    description     = "App traffic from web tier"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  ingress {
    description     = "SSH from a web server acting as bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}







# Compute modules/resources 

# EC2 Instance Module
resource "aws_instance" "web" {
  count = 2

  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
subnet_id = count.index == 0 ? data.aws_subnet.subnet_1.id : data.aws_subnet.subnet_2.id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.key_name

  user_data = file("${path.module}/install-web.sh")

  monitoring = true

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = {
    Name        = "${var.project_name}-web-${count.index + 1}"
    Environment = var.environment
    Tier        = "Web"
    ManagedBy   = "Terraform"
  }
}

resource "aws_instance" "app" {
  count = 2

  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
subnet_id = count.index == 0 ? data.aws_subnet.subnet_1.id : data.aws_subnet.subnet_2.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = var.key_name

  monitoring = true

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = {
    Name        = "${var.project_name}-app-${count.index + 1}"
    Environment = var.environment
    Tier        = "Application"
    ManagedBy   = "Terraform"
  }
}


resource "aws_cloudwatch_metric_alarm" "high_cpu_web" {
  alarm_name          = "high-cpu-web"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70

  dimensions = {
    InstanceId = aws_instance.web[0].id
  }

  alarm_description = "Alarm when CPU exceeds 70%"
}