terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.2"
    }

    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "catshop" {
  name = "catshop"
}

resource "docker_volume" "postgres_data" {
  name = "postgres-data"
}

resource "random_password" "postgres" {
  length  = 32
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_container" "postgres" {
  name  = "postgres"
  image = docker_image.postgres.image_id

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${random_password.postgres.result}"
  ]

  networks_advanced {
    name = docker_network.catshop.name
  }

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  count = 2

  name     = "web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.catshop.name
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"

    content = <<-EOT
      server {
        listen 80;
        default_type text/plain;

        location /health {
          return 200 "ok\n";
        }

        location /whoami {
          return 200 "$hostname\n";
        }
      }
    EOT
  }
}

resource "docker_container" "proxy" {
  name  = "proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.catshop.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"

    content = templatefile("${path.module}/nginx.conf.tftpl", {
      servers = docker_container.web[*].name
    })
  }
}