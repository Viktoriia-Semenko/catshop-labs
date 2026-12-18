terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.2"
    }
  }
}

locals {
  prefix       = "lab05-${var.environment}"
  image_digest = split("@", var.image_ref)[1]
}

resource "docker_network" "private" {
  name     = "${local.prefix}-network"
  internal = true
}

resource "docker_volume" "postgres_data" {
  name = "${local.prefix}-postgres-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_container" "postgres" {
  name    = "${local.prefix}-postgres"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${var.db_password}"
  ]

  networks_advanced {
    name = docker_network.private.name
  }

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_image" "app" {
  name         = var.image_ref
  keep_locally = true
}

resource "docker_container" "app" {
  count = 2

  name     = "${local.prefix}-app-${count.index}"
  hostname = "${local.prefix}-app-${count.index}"
  image    = docker_image.app.image_id
  restart  = "unless-stopped"

  env = [
    "APP_ENV=${var.environment}",
    "APP_SECRET=${var.app_secret}",
    "CAT_GREETING=${var.cat_greeting}",
    "DATABASE_URL=postgresql://catshop:${urlencode(var.db_password)}@${docker_container.postgres.name}:5432/catshop",
    "IMAGE_DIGEST=${local.image_digest}"
  ]

  networks_advanced {
    name = docker_network.private.name
  }
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "proxy" {
  name    = "${local.prefix}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.private.name
  }

  networks_advanced {
    name = var.edge_network
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      servers = docker_container.app[*].name
    })
  }
}
