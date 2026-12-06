data "http" "keycloak_discovery" {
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
      error_message = "Keycloak OIDC discovery did not return HTTP 200."
    }
  }
}

data "vault_kv_secret_v2" "keycloak" {
  mount = "secret"
  name  = "keycloak"
}

resource "vault_jwt_auth_backend" "oidc" {
  path               = "oidc"
  type               = "oidc"
  oidc_discovery_url = "${var.keycloak_url}/realms/${var.keycloak_realm}"
  oidc_client_id     = var.client_id
  oidc_client_secret = data.vault_kv_secret_v2.keycloak.data["client_secret"]
  default_role       = "devops"

  depends_on = [data.http.keycloak_discovery]
}

resource "vault_jwt_auth_backend_role" "devops" {
  backend        = vault_jwt_auth_backend.oidc.path
  role_name      = "devops"
  role_type      = "oidc"
  user_claim     = "sub"
  token_policies = ["default", "devops-admin"]
  oidc_scopes    = ["openid"]

  allowed_redirect_uris = [
    "${var.vault_public}/ui/vault/auth/oidc/oidc/callback",
    "http://127.0.0.1:8250/oidc/callback",
    "http://localhost:8250/oidc/callback",
  ]
}