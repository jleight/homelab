data "onepassword_vault" "this" {
  name = var.vault
}

data "onepassword_item" "broker" {
  for_each = var.archive.brokers

  vault = data.onepassword_vault.this.uuid
  title = each.value.item
}
