output "network" {
  value = docker_network.lab.name
}

output "volumes" {
  value = [for v in docker_volume.data : v.name]
}
