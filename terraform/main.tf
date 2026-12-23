terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
   region = var.aws_region
}

data "aws_key_pair" "existing" {
  key_name = "task-key"
}

data "aws_vpc" "default" {
  default = true
}


data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}



resource "aws_cloudwatch_log_group" "orders_logs" {
  name              = "/devops/orders-app"
  retention_in_days = 7
}



resource "aws_security_group" "app" {
  name        = "orders-service-sg"
  description = "Security group for Orders application"
  vpc_id      = data.aws_vpc.default.id

  # Application port
  ingress {
    description = "Allow application traffic"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

# SSH access
ingress {
  description = "Allow SSH access"
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}

 
  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "orders-service-sg"
  }
}


resource "aws_instance" "app" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  associate_public_ip_address = true
  key_name = data.aws_key_pair.existing.key_name


  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  # Attach EC2 IAM Instance Profile
  iam_instance_profile = aws_iam_instance_profile.app.name

  # Install Docker, authenticate to ECR,
 user_data = file("${path.module}/user_data.sh")

  # Wait for IAM permissions and Log Group
  depends_on = [
    aws_iam_role_policy.ecr_pull,
    aws_iam_role_policy.cloudwatch_logs,
    aws_iam_role_policy_attachment.ssm,
    aws_iam_instance_profile.app,
    aws_cloudwatch_log_group.orders_logs
  ]

  tags = {
    Name = "orders-service"
  }
}


# SNS Topic for CPU Alerts
resource "aws_sns_topic" "cpu_alerts" {
  name = "orders-service-cpu-alerts"
}

# Email Subscription
resource "aws_sns_topic_subscription" "cpu_email" {
  topic_arn = aws_sns_topic.cpu_alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# CloudWatch CPU Utilization Alarm
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "orders-service-high-cpu"
 
   alarm_description = <<-EOF
  ALERT: High CPU Utilization Detected!

  Application: Orders Service
  EC2 Instance: ${aws_instance.app.id}
  Metric: CPU Utilization
  Threshold: 80%
  Action Required: Investigate high CPU usage on the EC2 instance ${aws_instance.app.id}.

  Please check the EC2 instance and identify CPU-intensive processes.
  EOF


  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  period              = 60
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  alarm_actions = [
    aws_sns_topic.cpu_alerts.arn
  ]

}
