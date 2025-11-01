# Terraform Configuration for Docker Infrastructure
# This file demonstrates infrastructure provisioning using Docker (FREE!)

terraform {
  required_version = ">= 1.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Configure the Docker Provider
provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Create a Docker network
resource "docker_network" "terraform_network" {
  name = "terraform-demo-network"
  
  ipam_config {
    subnet = "172.20.0.0/16"
  }
}

# Create a Docker volume for persistent data
resource "docker_volume" "web_data" {
  name = "terraform-web-data"
}

# Create a Docker image for our web server
resource "docker_image" "nginx" {
  name = "nginx:alpine"
  keep_locally = true
}

# Create a custom Docker image with our content
resource "docker_image" "custom_web" {
  name = "terraform-demo-web:latest"
  
  build {
    context = "./web-content"
    tag     = ["terraform-demo-web:latest", "terraform-demo-web:${var.environment}"]
  }
}

# Create the main web server container
resource "docker_container" "web_server" {
  name  = "terraform-web-server"
  image = docker_image.custom_web.image_id
  
  ports {
    internal = 80
    external = var.web_port
  }
  
  volumes {
    volume_name    = docker_volume.web_data.name
    container_path = "/var/www/html"
  }
  
  networks_advanced {
    name = docker_network.terraform_network.name
  }
  
  env = [
    "ENVIRONMENT=${var.environment}",
    "PROJECT_NAME=${var.project_name}",
    "CREATED_BY=Terraform"
  ]
  
  restart = "unless-stopped"
}

# Create a database container (MySQL)
resource "docker_image" "mysql" {
  name = "mysql:8.0"
  keep_locally = true
}

resource "docker_container" "database" {
  name  = "terraform-database"
  image = docker_image.mysql.image_id
  
  ports {
    internal = 3306
    external = var.db_port
  }
  
  env = [
    "MYSQL_ROOT_PASSWORD=${var.db_password}",
    "MYSQL_DATABASE=${var.db_name}",
    "MYSQL_USER=${var.db_user}",
    "MYSQL_PASSWORD=${var.db_password}"
  ]
  
  networks_advanced {
    name = docker_network.terraform_network.name
  }
  
  restart = "unless-stopped"
}

# Create a monitoring container (Prometheus)
resource "docker_image" "prometheus" {
  name = "prom/prometheus:latest"
  keep_locally = true
}

resource "docker_container" "prometheus" {
  name  = "terraform-prometheus"
  image = docker_image.prometheus.image_id
  
  ports {
    internal = 9090
    external = var.monitoring_port
  }
  
  volumes {
    host_path      = "${path.cwd}/monitoring/prometheus.yml"
    container_path = "/etc/prometheus/prometheus.yml"
  }
  
  networks_advanced {
    name = docker_network.terraform_network.name
  }
  
  restart = "unless-stopped"
}

# Output values
output "web_server_url" {
  description = "URL to access the web server"
  value       = "http://localhost:${var.web_port}"
}

output "database_port" {
  description = "Port for database access"
  value       = var.db_port
}

output "monitoring_url" {
  description = "URL to access Prometheus monitoring"
  value       = "http://localhost:${var.monitoring_port}"
}

output "network_name" {
  description = "Name of the Docker network"
  value       = docker_network.terraform_network.name
}

output "containers" {
  description = "List of created containers"
  value = [
    docker_container.web_server.name,
    docker_container.database.name,
    docker_container.prometheus.name
  ]
}