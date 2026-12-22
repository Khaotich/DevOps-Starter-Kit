#!/usr/bin/env bash
# stack_guard.sh <vault|keycloak|postgres|harbor|forgejo>
# Exit 0 only if everything the Terraform stack needs for `destroy` is reachable.
# Used by infra/tasks/terragrunt.yml before destroying the Vault/OIDC/PostgreSQL stacks.
set -u
what="${1:?usage: stack_guard.sh vault|keycloak|postgres|harbor|forgejo}"
repo="$(cd "$(dirname "$0")/.." && pwd)"

# val <config file under config/> <key>  -> value of a simple "key: value" line
val() { sed -n "s/^$2:[[:space:]]*\"\{0,1\}\([^\"#]*[^\"# ]\)\"\{0,1\}.*/\1/p" "$repo/config/$1" | tr -d '\r' | head -1; }
warn() { echo "guard($what): $*" >&2; exit 1; }

domain="$(val common.yml dns_domain)"; prefix="$(val common.yml dns_prefix)"
vhost="$(val services/vault.yml hostname)"; vport="$(val services/vault.yml vault_port)"
vault_url="https://${vhost}.${domain}:${vport}"

[ -s /dev/shm/vault_root_token ] || warn "missing /dev/shm/vault_root_token"
curl -fsS --max-time 5 --cacert "$repo/pki/root.crt" -o /dev/null "$vault_url/v1/sys/health" 2>/dev/null \
  || warn "Vault at $vault_url is not reachable / sealed"

case "$what" in
  vault) ;;
  keycloak)
    kc="https://$(val services/sso.yml keycloak_service_name).${prefix}.${domain}"
    curl -fsS --max-time 5 --cacert "$repo/pki/root.crt" -o /dev/null \
      "$kc/realms/$(val services/sso.yml keycloak_realm)/.well-known/openid-configuration" 2>/dev/null \
      || warn "Keycloak at $kc is not reachable"
    ;;
  postgres)
    key="${HOME}/.ssh/$(basename "$(val common.yml ssh_private_file_path)")"
    ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
        -i "$key" "$(val common.yml ssh_username)@$(val services/postgresql.yml ip)" \
        'timeout 3 bash -c "echo > /dev/tcp/127.0.0.1/5432"' 2>/dev/null \
      || warn "PostgreSQL is not reachable over SSH"
    ;;
  harbor)
    hb="https://$(val services/harbor.yml harbor_service_name).${prefix}.${domain}"
    curl -fsS --max-time 5 --cacert "$repo/pki/root.crt" -o /dev/null "$hb/api/v2.0/ping" 2>/dev/null \
      || warn "Harbor at $hb is not reachable"
    ;;
  forgejo)
    fg="https://$(val services/forgejo.yml forgejo_service_name).${prefix}.${domain}"
    curl -fsS --max-time 5 --cacert "$repo/pki/root.crt" -o /dev/null "$fg/api/healthz" 2>/dev/null \
      || warn "Forgejo at $fg is not reachable"
    ;;
  *) warn "unknown target '$what'" ;;
esac
exit 0
