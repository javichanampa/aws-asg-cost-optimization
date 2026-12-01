output "asg_name" {
  description = "Nombre del Auto Scaling Group"
  value       = aws_autoscaling_group.this.name
}

output "asg_arn" {
  description = "ARN del Auto Scaling Group"
  value       = aws_autoscaling_group.this.arn
}

output "launch_template_id" {
  description = "ID de la plantilla de lanzamiento"
  value       = aws_launch_template.this.id
}

output "security_group_id" {
  description = "ID del Security Group asociado a las instancias del ASG"
  value       = aws_security_group.asg_instances.id
}
