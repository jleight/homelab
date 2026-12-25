data "onepassword_vault" "this" {
  count = local.enabled ? 1 : 0

  name = var.vault
}

data "onepassword_item" "matrix" {
  count = local.enabled ? 1 : 0

  vault = data.onepassword_vault.this[0].uuid
  title = "Matrix - alerts"
}

locals {
  matrix_fields = local.enabled ? {
    for f in flatten(data.onepassword_item.matrix[0].section[*].field) : f.label => f.value
  } : {}

  matrix_access_token = lookup(local.matrix_fields, "access token", null)
  matrix_room_id      = lookup(local.matrix_fields, "room id", null)
}

# Mounted into Alertmanager, whose config reads both keys as files.
resource "kubernetes_secret_v1" "alertmanager_matrix" {
  count = local.enabled ? 1 : 0

  metadata {
    namespace = module.namespace.name
    name      = "alertmanager-matrix"
  }

  data = {
    token = local.matrix_access_token
    url = format(
      "%s/_matrix/client/v3/rooms/%s/send/m.room.message",
      var.matrix_internal_base_url,
      urlencode(coalesce(local.matrix_room_id, "missing"))
    )
  }

  lifecycle {
    precondition {
      condition     = local.matrix_access_token != null && local.matrix_room_id != null
      error_message = "The \"Matrix - alerts\" 1Password item needs \"access token\" and \"room id\" fields."
    }
  }
}
