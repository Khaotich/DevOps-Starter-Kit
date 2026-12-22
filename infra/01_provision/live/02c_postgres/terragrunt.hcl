terraform {
  source = "${get_repo_root()}//infra/01_provision/live/02c_postgres"

  before_hook "ssh_tunnel_up" {
    commands = ["plan", "apply", "import", "refresh", "destroy"]
    execute = [
      "bash", "-c",
      "ssh -S ${local.tunnel_sock} -O exit ${local.ssh_user}@${local.postgres.ip} 2>/dev/null; ssh -M -S ${local.tunnel_sock} -f -N -o ExitOnForwardFailure=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -i ${local.ssh_key} -L 127.0.0.1:${local.tunnel_port}:127.0.0.1:${local.postgres.postgres_db_port} ${local.ssh_user}@${local.postgres.ip}"
    ]
  }

  after_hook "ssh_tunnel_down" {
    commands     = ["plan", "apply", "import", "refresh", "destroy"]
    run_on_error = true
    execute = [
      "bash", "-c",
      "ssh -S ${local.tunnel_sock} -O exit ${local.ssh_user}@${local.postgres.ip} 2>/dev/null || true"
    ]
  }
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependencies {
  paths = ["../02a_vault_config"]
}

locals {
  repo_root   = get_repo_root()
  base_config = yamldecode(file("${local.repo_root}/config/common.yml"))

  vault    = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  postgres = yamldecode(file("${local.repo_root}/config/services/postgresql.yml"))
  sso      = yamldecode(file("${local.repo_root}/config/services/sso.yml"))
  harbor   = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))
  forgejo  = yamldecode(file("${local.repo_root}/config/services/forgejo.yml"))

  ssh_user    = local.base_config.ssh_username
  ssh_key     = pathexpand(local.base_config.ssh_private_file_path)
  tunnel_port = 15432
  tunnel_sock = "/tmp/pg-tunnel-${local.postgres.hostname}.sock"
}

inputs = {
  vault_url    = "https://${local.vault.hostname}.${local.base_config.dns_domain}:${local.vault.vault_port}"
  root_ca_file = "${local.repo_root}/pki/root.crt"

  tunnel_port = local.tunnel_port

  databases = {
    keycloak = {
      db_user = local.sso.keycloak_db_user
      db_name = local.sso.keycloak_db_name
    }
    harbor = {
      db_user    = local.harbor.harbor_db_user
      db_name    = local.harbor.harbor_db_name
      extensions = ["pg_trgm", "uuid-ossp"]
    }
    forgejo = {
      db_user = local.forgejo.forgejo_db_user
      db_name = local.forgejo.forgejo_db_name
    }
  }
}