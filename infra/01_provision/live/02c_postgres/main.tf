resource "postgresql_role" "db" {
  for_each = var.databases

  name  = each.value.db_user
  login = true

  encrypted_password  = true
  password_wo         = ephemeral.vault_kv_secret_v2.db[each.key].data["db_password"]
  password_wo_version = each.value.password_version
}

resource "postgresql_database" "db" {
  for_each = var.databases

  name  = each.value.db_name
  owner = postgresql_role.db[each.key].name
}

resource "postgresql_extension" "db" {
  for_each = local.extensions

  name     = each.value.name
  database = postgresql_database.db[each.value.db].name
}

locals {
  extensions = merge([
    for key, db in var.databases : {
      for ext in db.extensions : "${key}/${ext}" => { db = key, name = ext }
    }
  ]...)
}

moved {
  from = postgresql_role.keycloak
  to   = postgresql_role.db["keycloak"]
}

moved {
  from = postgresql_database.keycloak
  to   = postgresql_database.db["keycloak"]
}