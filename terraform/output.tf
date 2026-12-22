output "ec2_instance_id" {
  description = "Instance ID of Orders application EC2"
  value       = aws_instance.app.id
}
