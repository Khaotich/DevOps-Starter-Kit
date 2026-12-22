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

variable "databases" {
  type = map(object({
    db_name          = string
    db_user          = string
    password_version = optional(number, 1)
    extensions       = optional(list(string), [])
  }))
  description = "Application databases. Key = Vault path secret/<key> holding db_password. Bump password_version to push a rotated password (write-only attribute)."
}