variable "vault_url" {
  type        = string
  description = "https://vault.<domain>:8200"
}

variable "root_ca_file" {
  type        = string
  description = "Path to the lab Root CA certificate (pki/root.crt)"
}

variable "harbor_url" {
  type        = string
  description = "Public Harbor URL (through HAProxy), e.g. https://harbor.sys.internal"
}

variable "harbor_admin_user" {
  type        = string
  description = "Local Harbor administrator (password: secret/harbor admin_password)"
}

variable "trivy_enabled" {
  type        = bool
  description = "Whether the Trivy scanner is installed (enables per-project vulnerability scanning)"
}

variable "keycloak_url" {
  type        = string
  description = "Public Keycloak URL (through HAProxy)"
}

variable "keycloak_realm" {
  type = string
}

variable "oidc_client_id" {
  type        = string
  description = "client_id of Harbor in Keycloak (created in 02d_keycloak_config)"
}

variable "oidc_admin_group" {
  type        = string
  description = "Keycloak group (groups claim) whose members are Harbor administrators"
}

variable "oidc_verify_cert" {
  type        = bool
  default     = true
  description = "Verify Keycloak's TLS certificate. Needs the lab CA inside Harbor (/data/ca_download); set false only to unblock."
}

variable "proxy_registries" {
  type = map(object({
    provider = string
    endpoint = string
  }))
  description = "Upstream registries. Key = name of the Harbor registry endpoint AND of the proxy-cache project."
}

variable "proxy_projects_public" {
  type        = bool
  default     = true
  description = "Allow anonymous pulls from the proxy-cache projects (lets docker/podman mirrors work without login)."
}
