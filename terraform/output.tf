output "ec2_instance_id" {
  description = "Instance ID of Orders application EC2"
  value       = aws_instance.app.id
}

output "application_url" {
  description = "Orders application URL"
  value       = "http://${aws_instance.app.public_ip}:5000/health"
}