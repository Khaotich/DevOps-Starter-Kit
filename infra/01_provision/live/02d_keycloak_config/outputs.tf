output "vault_client_uuid" {
  description = "Internal Keycloak UUID of the Vault client (needed for `terragrunt import`)"
  value       = keycloak_openid_client.vault.id
}

output "harbor_client_uuid" {
  description = "Internal Keycloak UUID of the Harbor client (needed for `terragrunt import`)"
  value       = keycloak_openid_client.harbor.id
}

output "forgejo_client_uuid" {
  description = "Internal Keycloak UUID of the Forgejo client (needed for `terragrunt import`)"
  value       = keycloak_openid_client.forgejo.id
}
