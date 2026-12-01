# AWS Auto Scaling Group (ASG) Cost Optimization Lab

Implementation of an AWS EC2 Auto Scaling Group (`auto-scaling-group-01`) with:
- Launch Template (`LAUNCH-TEMPLATE-01`) using Amazon Linux 2023, `t3.micro` (`standard` CPU credits), IMDSv2 enforced, an encrypted `gp3` root volume, and a closed Security Group (no inbound rules).
- Dynamic Target Tracking scaling policy (`ASGAverageCPUUtilization` at 50% by default).
- Daily scheduled actions (`Europe/Rome` time zone by default) to reduce costs outside office hours:
  - `scale-down-off-hours` (`20:00`): `desired = 0`, `min = 0`, `max = 1`.
  - `scale-up-office-hours` (`08:00`): `desired = 2`, `min = 1`, `max = 3`.
- CloudWatch monitoring and validation (ASG group metrics and EC2 instance metrics).

## Repository Structure
- `terraform/providers.tf`: AWS provider configuration and default tags.
- `terraform/variables.tf`: configurable environment, scheduling, and scaling variables.
- `terraform/main.tf`: security group, launch template, ASG, target tracking policy, and scheduled actions.
- `terraform/outputs.tf`: useful outputs (ASG name/ARN, launch template ID, and security group ID).
