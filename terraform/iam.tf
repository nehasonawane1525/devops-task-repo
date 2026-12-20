
# Get AWS account ID
data "aws_caller_identity" "current" {}


#create ec2 iam role
resource "aws_iam_role" "app" {
  name = "orders-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}


#IAM Policy to pass docker conatiner logs to aws cloudwatch log group

resource "aws_iam_role_policy" "ecr_pull" {
  name = "orders-ecr-pull-policy"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },
      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ]

        Resource = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.ecr_repository_name}"
      }
    ]
  })
}

# IAM Policy to get image from ecr to ec2-user

resource "aws_iam_role_policy" "cloudwatch_logs" {
  name = "orders-cloudwatch-logs-policy"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]

        Resource = "${aws_cloudwatch_log_group.orders_logs.arn}:log-stream:*"
      }
    ]
  })
}

# IAM Policy to allow EC2 to communicate with AWS Systems Manager

resource "aws_iam_role_policy_attachment" "ssm" {
  role = aws_iam_role.app.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


#IAM Instance Profile

resource "aws_iam_instance_profile" "app" {
  name = "orders-service-profile"
  role = aws_iam_role.app.name
}
