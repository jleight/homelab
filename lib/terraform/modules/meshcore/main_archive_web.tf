locals {
  archive_web_domain = "${var.archive.web.subdomain}.${var.archive.web.gateway_domain}"

  archive_web_users = jsonencode({
    for u in var.archive.web.users : u => random_password.archive_web[u].result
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

# The server's basic-auth users, as a JSON object of username to password.
resource "kubernetes_secret_v1" "archive_web" {
  metadata {
    namespace = module.namespace.name
    name      = "archive-web"
  }

  data = {
    "users.json" = local.archive_web_users
  }
}
