variable "aws_region" {
  description = "Región de AWS donde se despliega el laboratorio"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "ID de la VPC del laboratorio (ej. lab-vpc)"
  type        = string
}

variable "subnet_ids" {
  description = "Lista de IDs de subredes donde lanzará instancias el ASG"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "Debe especificar al menos un ID de subred en subnet_ids."
  }
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

variable "cpu_target_value" {
  description = "Porcentaje objetivo de utilización promedio de CPU"
  type        = number
  default     = 50

  validation {
    condition     = var.cpu_target_value > 0 && var.cpu_target_value <= 100
    error_message = "cpu_target_value debe estar entre 1 y 100."
  }
}

variable "schedule_time_zone" {
  description = "Zona horaria IANA para las acciones programadas del ASG"
  type        = string
  default     = "Europe/Rome"
}

variable "tags" {
  description = "Etiquetas comunes para los recursos del laboratorio"
  type        = map(string)
  default = {
    Project   = "aws-asg-cost-optimization"
    ManagedBy = "Terraform"
  }
}
