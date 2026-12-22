data "http" "forgejo_ready" {
  url         = "${var.forgejo_url}/api/healthz"
  ca_cert_pem = file(var.root_ca_file)

  retry {
    attempts     = 30
    min_delay_ms = 10000
    max_delay_ms = 10000
  }

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Forgejo did not return HTTP 200 for /api/healthz."
    }
  }
}

data "vault_kv_secret_v2" "harbor_ci" {
  mount = "secret"
  name  = "harbor-ci"
}

resource "forgejo_organization" "this" {
  name        = var.org_name
  description = var.org_description

  depends_on = [data.http.forgejo_ready]
}

resource "forgejo_repository" "this" {
  for_each = var.repositories

  owner       = forgejo_organization.this.name
  name        = each.key
  description = each.value.description
  private     = true
  auto_init   = false
}

resource "random_id" "runner" {
  byte_length = 20
}

locals {
  runner_secret = random_id.runner.hex
  ascii_hex = {
    "0" = "30", "1" = "31", "2" = "32", "3" = "33", "4" = "34", "5" = "35", "6" = "36", "7" = "37",
    "8" = "38", "9" = "39", "a" = "61", "b" = "62", "c" = "63", "d" = "64", "e" = "65", "f" = "66",
  }
  runner_uuid_hex = join("", [for c in split("", substr(local.runner_secret, 0, 16)) : local.ascii_hex[c]])
  runner_uuid = join("-", [
    substr(local.runner_uuid_hex, 0, 8),
    substr(local.runner_uuid_hex, 8, 4),
    substr(local.runner_uuid_hex, 12, 4),
    substr(local.runner_uuid_hex, 16, 4),
    substr(local.runner_uuid_hex, 20, 12),
  ])
}

resource "terraform_data" "runner_registration" {
  triggers_replace = [local.runner_secret, var.runner_name, var.runner_scope]

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    environment = {
      RUNNER_SECRET = local.runner_secret
      EXPECTED_UUID = local.runner_uuid
    }
    command = <<-EOT
      set -uo pipefail
      out=$(printf '%s' "$RUNNER_SECRET" | ssh -T \
        -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes \
        -i '${var.ssh_key_file}' '${var.ssh_user}@${var.forgejo_ssh_host}' \
        'sudo /usr/local/sbin/forgejo-admin forgejo-cli actions register --name "${var.runner_name}" ${var.runner_scope != "" ? "--scope ${var.runner_scope}" : ""} --secret "$(cat)"' 2>&1)
      rc=$?
      echo "$out"
      if [ $rc -ne 0 ]; then echo "runner registration failed (exit $rc)" >&2; exit 1; fi
      echo "$out" | grep -q "$EXPECTED_UUID" || { echo "registration did not report the expected UUID $EXPECTED_UUID" >&2; exit 1; }
    EOT
  }

  depends_on = [forgejo_organization.this]
}

resource "vault_kv_secret_v2" "runner" {
  mount = "secret"
  name  = "forgejo-runner"

  data_json = jsonencode({
    secret = local.runner_secret
    uuid   = local.runner_uuid
  })

  depends_on = [terraform_data.runner_registration]
}

resource "forgejo_organization_action_secret" "harbor_username" {
  organization = forgejo_organization.this.name
  name         = "HARBOR_USERNAME"
  data         = data.vault_kv_secret_v2.harbor_ci.data["username"]
}

resource "forgejo_organization_action_secret" "harbor_password" {
  organization = forgejo_organization.this.name
  name         = "HARBOR_PASSWORD"
  data         = data.vault_kv_secret_v2.harbor_ci.data["password"]
}

resource "forgejo_organization_action_variable" "harbor_registry" {
  organization = forgejo_organization.this.name
  name         = "HARBOR_REGISTRY"
  data         = var.harbor_registry
}

data "vault_kv_secret_v2" "forgejo" {
  mount = "secret"
  name  = "forgejo"
}

resource "terraform_data" "oidc_source" {
  triggers_replace = [
    sha256(data.vault_kv_secret_v2.forgejo.data["client_secret"]),
    var.keycloak_url, var.keycloak_realm, var.oidc_client_id, var.oidc_source_name, var.oidc_admin_group,
  ]

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    environment = {
      OIDC_SECRET = data.vault_kv_secret_v2.forgejo.data["client_secret"]
    }
    command = <<-EOT
      set -euo pipefail
      { printf '%s\n' "$OIDC_SECRET"; cat <<'REMOTE'
      name=$1; client=$2; url=$3; group=$4
      adm="sudo /usr/local/sbin/forgejo-admin"
      id=$($adm admin auth list | awk -v n="$name" '$2==n {print $1}')
      args=(--name "$name" --provider openidConnect --key "$client" --secret "$S"
            --auto-discover-url "$url" --scopes openid --scopes profile --scopes email
            --group-claim-name groups --admin-group "$group")
      if [ -n "$id" ]; then
        $adm admin auth update-oauth --id "$id" "$${args[@]}"
      else
        $adm admin auth add-oauth "$${args[@]}"
      fi
      REMOTE
      } | ssh -T -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes \
          -i '${var.ssh_key_file}' '${var.ssh_user}@${var.forgejo_ssh_host}' \
          'read -r S; export S; bash -s -- ${var.oidc_source_name} ${var.oidc_client_id} ${var.keycloak_url}/realms/${var.keycloak_realm}/.well-known/openid-configuration ${var.oidc_admin_group}'
    EOT
  }

  depends_on = [forgejo_organization.this]
}
