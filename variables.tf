# variables.tf
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "terraform-docker-demo"
}

variable "web_port" {
  description = "Port for web server"
  type        = number
  default     = 8081
}

variable "db_port" {
  description = "Port for database"
  type        = number
  default     = 3306
}

variable "monitoring_port" {
  description = "Port for monitoring"
  type        = number
  default     = 9090
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "terraform_demo"
}

variable "db_user" {
  description = "Database user"
  type        = string
  default     = "terraform_user"
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "terraform_password"
}
