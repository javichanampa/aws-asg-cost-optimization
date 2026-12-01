# AWS Auto Scaling Group (ASG) Cost Optimization Lab

Implementación de un Auto Scaling Group (`auto-scaling-group-01`) sobre AWS EC2 con:
- Launch Template (`LAUNCH-TEMPLATE-01`) usando Amazon Linux 2023 y `t3.micro`.
- Política de escalado dinámico por seguimiento de objetivo (*Target Tracking*) al 50% de uso promedio de CPU.
- Acciones programadas diarias para ahorrar costos fuera de horario laboral:
  - `scale-down-off-hours` (20:00): desired = 0, min = 0, max = 1.
  - `scale-up-office-hours` (08:00): desired = 2, min = 1, max = 3.
- Monitoreo y validación en CloudWatch (métricas por ASG y por instancia).

## Estructura del repositorio
- `terraform/providers.tf`: configuración del provider AWS.
- `terraform/variables.tf`: variables parametrizables del entorno y escalado.
- `terraform/main.tf`: launch template, ASG, target tracking y scheduled actions.
- `terraform/outputs.tf`: salidas útiles (nombres, IDs y ARN del ASG).
