provider "vault" {
  address      = var.vault_url
  ca_cert_file = var.root_ca_file
}

ephemeral "vault_kv_secret_v2" "postgres" {
  mount = "secret"
  name  = "postgres"
}

ephemeral "vault_kv_secret_v2" "db" {
  for_each = var.databases

  mount = "secret"
  name  = each.key
}

provider "postgresql" {
  host            = "127.0.0.1"
  port            = var.tunnel_port
  database        = "postgres"
  username        = "postgres"
  password        = ephemeral.vault_kv_secret_v2.postgres.data["admin_password"]
  sslmode         = "require"
  connect_timeout = 15
  superuser       = true
}