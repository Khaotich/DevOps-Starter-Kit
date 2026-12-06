variable "vault_url" {
  type = string
}

variable "root_ca_file" {
  type = string
}

variable "tunnel_port" {
  type        = number
  description = "Local end of the SSH tunnel to PostgreSQL (see terragrunt.hcl hooks)"
}

variable "keycloak_db_user" {
  type = string
}

variable "keycloak_db_name" {
  type = string
}

variable "keycloak_db_password_version" {
  type        = number
  default     = 1
  description = "Bump to push a rotated secret/keycloak db_password to the role (write-only password)"
}