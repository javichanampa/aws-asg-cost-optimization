data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "asg_instances" {
  name_prefix = "asg-instances-sg-"
  description = "Security group cerrado sin reglas entrantes para las instancias del ASG"
  vpc_id      = var.vpc_id

  egress {
    description = "Salida HTTPS para SSM, repositorios de paquetes y CloudWatch"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "asg-instances-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_launch_template" "this" {
  name_prefix            = "LAUNCH-TEMPLATE-01-"
  image_id               = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.asg_instances.id]

  credit_specification {
    cpu_credits = "standard"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_type           = "gp3"
      volume_size           = 8
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = merge(var.tags, { Name = "LAUNCH-TEMPLATE-01" })
  }

  tag_specifications {
    resource_type = "volume"
    tags          = merge(var.tags, { Name = "LAUNCH-TEMPLATE-01" })
  }

  tags = {
    Name = "LAUNCH-TEMPLATE-01"
  }
}

resource "aws_autoscaling_group" "this" {
  name                = "auto-scaling-group-01"
  vpc_zone_identifier = var.subnet_ids
  desired_capacity    = 2
  min_size            = 1
  max_size            = 3

  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances",
  ]

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "auto-scaling-group-01"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = { for k, v in var.tags : k => v if k != "Name" }
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    ignore_changes = [desired_capacity, min_size, max_size]
  }
}

resource "aws_autoscaling_policy" "cpu_target_tracking" {
  name                   = "cpu-target-tracking-50"
  autoscaling_group_name = aws_autoscaling_group.this.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = var.cpu_target_value
  }
}

resource "aws_autoscaling_schedule" "scale_down_off_hours" {
  scheduled_action_name  = "scale-down-off-hours"
  autoscaling_group_name = aws_autoscaling_group.this.name
  min_size               = 0
  max_size               = 1
  desired_capacity       = 0
  recurrence             = "0 20 * * *"
  time_zone              = var.schedule_time_zone
}

resource "aws_autoscaling_schedule" "scale_up_office_hours" {
  scheduled_action_name  = "scale-up-office-hours"
  autoscaling_group_name = aws_autoscaling_group.this.name
  min_size               = 1
  max_size               = 3
  desired_capacity       = 2
  recurrence             = "0 8 * * *"
  time_zone              = var.schedule_time_zone
}
