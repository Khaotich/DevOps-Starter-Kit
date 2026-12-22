locals {
  secrets_dir = pathexpand("~/.ansible/secrets")

  generated_secrets = {
    keycloak = ["client_secret", "admin_password", "db_password"]
    harbor   = ["client_secret", "admin_password", "db_password"]
    forgejo  = ["admin_password", "db_password", "client_secret"]
    postgres = ["admin_password"]
  }
  generated_fields = toset(flatten([
    for path, fields in local.generated_secrets : [for f in fields : "${path}/${f}"]
  ]))
}

resource "vault_mount" "kv" {
  path    = "secret"
  type    = "kv"
  options = { version = "2" }
}

resource "vault_auth_backend" "approle" {
  type = "approle"
}

resource "vault_mount" "pki_int" {
  path                  = "pki_int"
  type                  = "pki"
  max_lease_ttl_seconds = 157680000 # 43800h
}

resource "vault_pki_secret_backend_intermediate_cert_request" "int" {
  backend     = vault_mount.pki_int.path
  type        = "internal"
  common_name = var.intermediate_common_name
  key_type    = "ec"
  key_bits    = 384
}

data "external" "sign_intermediate" {
  program = ["bash", "${var.repo_root}/scripts/pki_sign_external.sh"]
  query = {
    csr     = vault_pki_secret_backend_intermediate_cert_request.int.csr
    days    = tostring(var.intermediate_days)
    profile = "intermediate"
  }
}

resource "vault_pki_secret_backend_intermediate_set_signed" "int" {
  backend     = vault_mount.pki_int.path
  certificate = "${data.external.sign_intermediate.result.certificate}\n${file(var.root_ca_file)}"
}

resource "vault_pki_secret_backend_config_urls" "int" {
  backend                 = vault_mount.pki_int.path
  issuing_certificates    = ["${var.vault_url}/v1/pki_int/ca"]
  crl_distribution_points = ["${var.vault_url}/v1/pki_int/crl"]

  depends_on = [vault_pki_secret_backend_intermediate_set_signed.int]
}

resource "vault_pki_secret_backend_role" "lab_servers" {
  backend           = vault_mount.pki_int.path
  name              = "lab-servers"
  allowed_domains   = [var.dns_domain]
  allow_subdomains  = true
  allow_ip_sans     = true
  key_type          = "ec"
  key_bits          = 256
  ttl               = "259200"  # 72h
  max_ttl           = "2592000" # 720h
  server_flag       = true
  client_flag       = true
  require_cn        = false

  depends_on = [vault_pki_secret_backend_config_urls.int]
}

resource "vault_policy" "ansible" {
  name   = "ansible-policy"
  policy = file("${path.module}/policies/ansible-policy.hcl")
}

resource "vault_policy" "pki_issue" {
  name   = "pki-issue"
  policy = file("${path.module}/policies/pki-issue-policy.hcl")
}

resource "vault_policy" "devops_admin" {
  name   = "devops-admin"
  policy = file("${path.module}/policies/devops-admin-policy.hcl")
}

resource "vault_approle_auth_backend_role" "agent" {
  for_each = var.agent_hosts

  backend               = vault_auth_backend.approle.path
  role_name             = "agent-${each.key}"
  token_policies        = [vault_policy.pki_issue.name]
  token_ttl             = 3600  # 1h
  token_max_ttl         = 14400 # 4h
  secret_id_bound_cidrs = ["${each.value}/32"]
  token_bound_cidrs     = ["${each.value}/32"]
}

resource "vault_approle_auth_backend_role_secret_id" "agent" {
  for_each = var.agent_hosts

  backend   = vault_auth_backend.approle.path
  role_name = vault_approle_auth_backend_role.agent[each.key].role_name
}

resource "local_sensitive_file" "agent_role_id" {
  for_each = var.agent_hosts

  filename             = "${local.secrets_dir}/agent-${each.key}.role_id"
  content              = vault_approle_auth_backend_role.agent[each.key].role_id
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "local_sensitive_file" "agent_secret_id" {
  for_each = var.agent_hosts

  filename             = "${local.secrets_dir}/agent-${each.key}.secret_id"
  content              = vault_approle_auth_backend_role_secret_id.agent[each.key].secret_id
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "vault_approle_auth_backend_role" "ansible" {
  backend            = vault_auth_backend.approle.path
  role_name          = "ansible"
  token_policies     = [vault_policy.ansible.name]
  token_ttl          = 3600
  token_max_ttl      = 14400
  secret_id_ttl      = 0
  secret_id_num_uses = 0
}

resource "vault_approle_auth_backend_role_secret_id" "ansible" {
  backend   = vault_auth_backend.approle.path
  role_name = vault_approle_auth_backend_role.ansible.role_name
}

resource "local_sensitive_file" "ansible_creds" {
  filename             = pathexpand(var.ansible_creds_file)
  file_permission      = "0600"
  directory_permission = "0700"
  content              = <<-EOT
    VAULT_ROLE_ID: "${vault_approle_auth_backend_role.ansible.role_id}"
    VAULT_SECRET_ID: "${vault_approle_auth_backend_role_secret_id.ansible.secret_id}"
  EOT
}

resource "random_password" "generated" {
  for_each = local.generated_fields

  length           = 32
  special          = true
  override_special = "!@#$%^&*()-_=+"
}

resource "vault_kv_secret_v2" "generated" {
  for_each = local.generated_secrets

  mount = vault_mount.kv.path
  name  = each.key
  data_json = jsonencode({
    for f in each.value : f => random_password.generated["${each.key}/${f}"].result
  })
}
