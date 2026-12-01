locals {
  archive_web_domain = "${var.archive.web.subdomain}.${var.archive.web.gateway_domain}"

  archive_web_users = jsonencode({
    for u in var.archive.web.users : u => random_password.archive_web[u].result
  })

  # The server's archive.yaml. Keyed channels get their key from 1Password;
  # the server publishes only each key's one-byte hash.
  archive_web_config = yamlencode({
    for k, v in {
      description        = var.archive.web.archive.description
      timeZone           = var.archive.web.archive.time_zone
      regionTimeZones    = var.archive.web.archive.region_time_zones
      publishChannelKeys = var.archive.web.archive.publish_channel_keys
      defaultRegions     = var.archive.web.archive.default_regions
      regionNames        = var.archive.web.archive.region_names
      channels = [
        for c in var.archive.web.archive.channels : merge(
          { name = c.name },
          c.item != null ? { key = data.onepassword_item.channel[c.name].password } : {}
        )
      ]
    } : k => v if v != null
  })
}

resource "random_password" "archive_web" {
  for_each = var.archive.web.users

  length  = 32
  special = false
}

# Where people (and the agents they hand it to) get their credentials.
resource "onepassword_item" "archive_web" {
  for_each = var.archive.web.users

  title    = "MeshCore Archive - ${each.key}"
  category = "login"
  vault    = data.onepassword_vault.this.uuid

  url      = "https://${local.archive_web_domain}"
  username = each.key
  password = random_password.archive_web[each.key].result
}

# The server's basic-auth users (a JSON object of username to password) and its
# archive description, which holds channel keys.
resource "kubernetes_secret_v1" "archive_web" {
  metadata {
    namespace = module.namespace.name
    name      = "archive-web"
  }

  data = {
    "users.json"   = local.archive_web_users
    "archive.yaml" = local.archive_web_config
  }
}
