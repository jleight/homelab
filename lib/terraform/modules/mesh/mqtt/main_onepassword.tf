# One Login item per internal user, holding the in-cluster URL as well as the
# credentials, so a consumer can be pointed at the broker by item name alone
# instead of depending on this stack's outputs.
resource "onepassword_item" "internal_user" {
  for_each = local.enabled ? toset(var.internal_users) : []

  title    = "VerneMQ - ${each.key}"
  category = "login"
  vault    = data.onepassword_vault.this[0].uuid

  url      = "tcp://${local.vernemq_host}:1883"
  username = each.key
  password = random_password.user[each.key].result
}
