terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  
}


resource "docker_network" "public_net" {
  name       = "public_net"
  attachable = true
}

resource "docker_network" "private_net" {
  name       = "private_net"
  internal   = true
  attachable = true
}


resource "docker_volume" "pgdata" {
  name = "pgdata_secure"
}


resource "docker_image" "backend" {
  name = "secure-backend:latest"
  build {
    context = "${path.module}/../../../apps/backend"
    dockerfile = "dockerfile"
  }
}

resource "docker_image" "frontend" {
  name = "secure-frontend:latest"
  build {
    context = "${path.module}/../../../apps/frontend"
    dockerfile = "dockerfile"
  }
}

resource "docker_image" "postgres" {
  name = "secure-postgres:latest"
  build {
    context    = "${path.module}/../../../apps/postgres"
    dockerfile = "Dockerfile.postgres"
  }
}


resource "docker_container" "postgres" {
  name    = "postgres"
  image   = docker_image.postgres.name
  restart = "always"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}"
  ]

  mounts {
    target = "/var/lib/postgresql/data"
    source = docker_volume.pgdata.name
    type   = "volume"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
    start_period = "10s"
  }

  networks_advanced {
    name    = docker_network.private_net.name
    aliases = ["postgres"]
  }
}


resource "docker_container" "backend" {
  name    = "backend"
  image   = docker_image.backend.name
  restart = "always"

  env = [
    "DB_HOST=postgres",
    "DB_PORT=5432",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${var.db_password}",
    "DB_NAME=${var.db_name}",
    "PORT=${var.backend_port}"
  ]

  networks_advanced {
    name    = docker_network.private_net.name
    aliases = ["backend"]
  }


  depends_on = [docker_container.postgres]
}


resource "docker_container" "frontend" {
  name    = "frontend"
  image   = docker_image.frontend.name
  restart = "always"

  ports {
    internal = 80
    external = var.frontend_host_port
  }


  networks_advanced {
    name = docker_network.public_net.name
  }

  networks_advanced {
    name = docker_network.private_net.name
  }

    healthcheck {
    test     = ["CMD-SHELL", "curl -f http://backend:${var.backend_port}/api || exit 1"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
    start_period = "10s"
  }

  depends_on = [docker_container.backend]
}
