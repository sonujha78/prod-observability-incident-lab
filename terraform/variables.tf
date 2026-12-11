variable "docker_host" {
  description = "Docker daemon address (change for a remote host)"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "project" {
  description = "Prefix for all resource names"
  type        = string
  default     = "lab"
}

variable "volumes" {
  description = "Persistent volumes used by the stack"
  type        = list(string)
  default     = ["postgres", "redis", "prometheus", "grafana", "loki", "alertmanager"]
}
