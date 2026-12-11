terraform {
  required_version = ">= 1.5"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "lab" {
  name = "${var.project}-net"
}

resource "docker_volume" "data" {
  for_each = toset(var.volumes)
  name     = "${var.project}-${each.key}"
}
