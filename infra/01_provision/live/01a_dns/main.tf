locals {
  zone         = "${var.dns_domain}."
  octets       = split(".", var.network)
  reverse_zone = "${local.octets[2]}.${local.octets[1]}.${local.octets[0]}.in-addr.arpa."
}

provider "dns" {
  update {
    server        = var.dns_server
    key_name      = "terraform-update."
    key_algorithm = "hmac-sha256"
    key_secret    = var.secrets_config.dns_tsig_secret
  }
}

resource "dns_a_record_set" "host" {
  for_each = var.hosts

  zone      = local.zone
  name      = each.key
  addresses = [each.value]
  ttl       = var.ttl
}

resource "dns_a_record_set" "edge_wildcard" {
  zone      = local.zone
  name      = "*.${var.dns_prefix}"
  addresses = [var.edge_ip]
  ttl       = var.ttl
}

resource "dns_ptr_record" "host" {
  for_each = var.hosts

  zone = local.reverse_zone
  name = split(".", each.value)[3]
  ptr  = "${each.key}.${local.zone}"
  ttl  = var.ttl
}
