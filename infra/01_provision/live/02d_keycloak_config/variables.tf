variable "vault_url" {
  type        = string
  description = "https://vault.<domain>:8200"
}

variable "root_ca_file" {
  type        = string
  description = "Path to the lab Root CA certificate (pki/root.crt)"
}

variable "keycloak_url" {
  type        = string
  description = "Public Keycloak URL (through HAProxy), e.g. https://keycloak.sys.internal"
}

variable "keycloak_realm" {
  type        = string
  description = "Realm that holds the managed clients (must already exist; 'master' by default)"
}

variable "keycloak_admin_user" {
  type        = string
  description = "Bootstrap admin created by Ansible (kc.sh bootstrap-admin)"
}

variable "vault_public_url" {
  type        = string
  description = "Public Vault URL (through HAProxy), used for the client root URL, redirects and web origins"
}

variable "vault_client_id" {
  type        = string
  description = "OIDC client_id of Vault in Keycloak"
}

variable "harbor_public_url" {
  type        = string
  description = "Public Harbor URL (through HAProxy)"
}

variable "harbor_client_id" {
  type        = string
  description = "OIDC client_id of Harbor in Keycloak"
}

variable "harbor_admin_group" {
  type        = string
  description = "Keycloak group whose members become Harbor administrators"
}

variable "harbor_admins" {
  type        = list(string)
  description = "Keycloak usernames added to the Harbor admin group"
}

variable "forgejo_public_url" {
  type        = string
  description = "Public Forgejo URL (through HAProxy)"
}

variable "forgejo_client_id" {
  type        = string
  description = "OIDC client_id of Forgejo in Keycloak"
}

variable "forgejo_oidc_source_name" {
  type        = string
  description = "Name of the authentication source in Forgejo (part of the OAuth2 callback URL)"
}

variable "forgejo_admin_group" {
  type        = string
  description = "Keycloak group whose members become Forgejo administrators"
}
