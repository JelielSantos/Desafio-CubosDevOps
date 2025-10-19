variable "db_name" {
  type        = string
  description = "Nome do banco de dados"
}

variable "db_user" {
  type        = string
  description = "Usuário do banco de dados"
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "Senha do banco de dados"
}

variable "frontend_host_port" {
  type        = number
  default     = 8080
  description = "Porta externa para o frontend"
}

variable "backend_port" {
  type        = number
  default     = 3000
  description = "Porta interna exposta pelo backend"
}
