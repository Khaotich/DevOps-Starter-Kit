variable "proxmox_config" {
  type    = any
  default = null
}

variable "secrets_config" {
  type      = any
  sensitive = true
}

variable "dns_server" {
  type        = string
  description = "IP of the BIND server that accepts dynamic updates"
}

variable "dns_domain" {
  type = string
}

variable "dns_prefix" {
  type = string
}

variable "network" {
  type        = string
  description = "Network address, e.g. 10.0.0.0"
}

variable "cidr" {
  type        = string
  description = "Prefix length of the lab network"

  validation {
    condition     = var.cidr == "24"
    error_message = "The reverse zone is derived for a /24 network only."
  }
}

variable "hosts" {
  type        = map(string)
  description = "hostname => IPv4 address"
}

variable "edge_ip" {
  type        = string
  description = "IP of the HAProxy edge (target of the wildcard record)"
}

variable "ttl" {
  type    = number
  default = 180
}
