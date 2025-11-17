output "security_group_id" {
  description = "Security group ID for compute resources"
  value       = aws_security_group.compute.id
}

output "instance_ids" {
  description = "EC2 instance IDs"
  value       = aws_instance.main[*].id
}

output "instance_private_ips" {
  description = "Private IP addresses of EC2 instances"
  value       = aws_instance.main[*].private_ip
}

output "load_balancer_dns" {
  description = "DNS name of the load balancer"
  value       = try(aws_lb.main[0].dns_name, "")
}

output "load_balancer_arn" {
  description = "ARN of the load balancer"
  value       = try(aws_lb.main[0].arn, "")
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = try(aws_lb_target_group.main[0].arn, "")
}

output "iam_role_arn" {
  description = "IAM role ARN for EC2 instances"
  value       = aws_iam_role.ec2_role.arn
}
