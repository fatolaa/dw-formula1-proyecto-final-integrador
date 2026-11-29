variable "location" {
  description = "Region de Azure donde se despliega todo"
  type        = string
  default     = "brazilsouth"
}

variable "sufijo" {
  description = "Sufijo para que los nombres globales no choquen"
  type        = string
  default     = "8018968"
}

variable "sql_admin_password" {
  description = "Contrasena del administrador SQL (Terraform la pide al ejecutar, no se guarda en el repo)"
  type        = string
  sensitive   = true
}
