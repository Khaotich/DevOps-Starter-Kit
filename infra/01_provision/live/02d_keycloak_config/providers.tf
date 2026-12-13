provider "vault" {
  address      = var.vault_url
  ca_cert_file = var.root_ca_file
}

ephemeral "vault_kv_secret_v2" "keycloak" {
  mount = "secret"
  name  = "keycloak"
}

provider "keycloak" {
  url                 = var.keycloak_url
  realm               = "master"
  client_id           = "admin-cli"
  username            = var.keycloak_admin_user
  password            = ephemeral.vault_kv_secret_v2.keycloak.data["admin_password"]
  root_ca_certificate = file(var.root_ca_file)

  initial_login  = false
  client_timeout = 60
}