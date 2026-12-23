
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ecr_repository_url" {
  description = "ECR repository URL without image tag"
  type        = string
}

variable "ecr_repository_name" {
  description = "ECR repository name"
  type        = string
}

variable "app_port" {
  description = "Flask application port"
  type        = number
  default     = 5000
}


variable "notification_email" {
  description = "Email address for EC2 CPU alerts"
  type        = string

}