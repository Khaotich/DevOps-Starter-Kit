resource "postgresql_role" "keycloak" {
  name  = var.keycloak_db_user
  login = true

  encrypted_password  = true
  password_wo         = ephemeral.vault_kv_secret_v2.keycloak.data["db_password"]
  password_wo_version = var.keycloak_db_password_version
}

resource "postgresql_database" "keycloak" {
  name  = var.keycloak_db_name
  owner = postgresql_role.keycloak.name
}