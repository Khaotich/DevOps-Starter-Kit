output "vault_client_uuid" {
  description = "Internal Keycloak UUID of the Vault client (needed for `terragrunt import`)"
  value       = keycloak_openid_client.vault.id
}