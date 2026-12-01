# AWS Auto Scaling Group — Cost Optimization Lab

Terraform configuration for an EC2 Auto Scaling Group (`auto-scaling-group-01`) combining CPU-based target tracking with scheduled off-hours scaling to avoid paying for idle instances outside working hours.

## What This Configuration Builds

* **Launch Template (`LAUNCH-TEMPLATE-01`):** Uses a dynamic `aws_ami` lookup to fetch the latest Amazon Linux 2023 AMI on `t3.micro` instances (`standard` CPU credits, IMDSv2 required, encrypted `gp3` root volume) instead of hardcoding region-specific AMI IDs.
* **Security Group:** Zero inbound rules (`SSH` and `HTTP` closed) with `create_before_destroy` enabled, keeping instances isolated from public ingress.
* **Auto Scaling Group (`auto-scaling-group-01`):** Runs across target subnets (`min: 1`, `desired: 2`, `max: 3`) with CloudWatch group metrics enabled and `ignore_changes` on capacity fields.
* **Scaling Policies:**
  * **Target Tracking:** Keeps average CPU utilization around **50%**.
  * **Scheduled Actions (`Europe/Rome`):** Scales down to `0` instances every day at `20:00` (`scale-down-off-hours`) and restores baseline capacity (`desired: 2`) at `08:00` (`scale-up-office-hours`).

## Files

* `terraform/providers.tf` — Terraform and AWS provider (`~> 5.0`) version constraints and `default_tags`.
* `terraform/variables.tf` — Input variables for region, `vpc_id`, `subnet_ids`, instance type, scaling thresholds, and schedule time zone.
* `terraform/main.tf` — AMI data source, Security Group, Launch Template, ASG, Target Tracking policy, and Scheduled Actions.
* `terraform/outputs.tf` — ASG name, ARN, Launch Template ID, and Security Group ID.

## Usage

```bash
cd terraform
terraform init
terraform validate
terraform plan -var="vpc_id=vpc-xxxxx" -var="subnet_ids=[\"subnet-xxxxx\",\"subnet-yyyyy\"]"
```
