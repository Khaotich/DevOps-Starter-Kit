data "http" "keycloak_ready" {
  url         = "${var.keycloak_url}/realms/${var.keycloak_realm}/.well-known/openid-configuration"
  ca_cert_pem = file(var.root_ca_file)

  retry {
    attempts     = 30
    min_delay_ms = 10000
    max_delay_ms = 10000
  }

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Keycloak did not return HTTP 200 for OIDC discovery."
    }
  }
}

data "vault_kv_secret_v2" "keycloak" {
  mount = "secret"
  name  = "keycloak"
}

data "keycloak_realm" "this" {
  realm = var.keycloak_realm

  depends_on = [data.http.keycloak_ready]
}

resource "keycloak_openid_client" "vault" {
  realm_id    = data.keycloak_realm.this.realm
  client_id   = var.vault_client_id
  name        = "Vault UI & CLI"
  description = "OIDC client for logging into HashiCorp Vault"
  enabled     = true

  access_type   = "CONFIDENTIAL"
  client_secret = data.vault_kv_secret_v2.keycloak.data["client_secret"]

  standard_flow_enabled        = true
  direct_access_grants_enabled = false

  root_url = var.vault_public_url
  base_url = "/ui/vault/auth/oidc/oidc/callback"

  valid_redirect_uris = [
    "${var.vault_public_url}/ui/vault/auth/oidc/oidc/callback",
    "http://127.0.0.1:8250/oidc/callback",
    "http://localhost:8250/oidc/callback",
  ]

  web_origins = [var.vault_public_url]
}
