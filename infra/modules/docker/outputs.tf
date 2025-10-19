output "frontend_url" {
  value       = "http://localhost:${var.frontend_host_port}"
  description = "URL para acessar o frontend"
}

output "private_network" {
  value = docker_network.private_net.name
}

output "public_network" {
  value = docker_network.public_net.name
}
