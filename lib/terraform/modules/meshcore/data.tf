module "ipam" {
  source = "../_registry/ipam"

  environment = local.environment
}

data "onepassword_vault" "this" {
  name = var.vault
}

data "onepassword_item" "broker" {
  for_each = var.archive.brokers

  vault = data.onepassword_vault.this.uuid
  title = each.value.item
}

data "onepassword_item" "corescope_mqtt" {
  vault = data.onepassword_vault.this.uuid
  title = var.corescope.mqtt.item
}

data "onepassword_item" "channel" {
  for_each = { for c in var.archive.web.archive.channels : c.name => c.item if c.item != null }

  vault = data.onepassword_vault.this.uuid
  title = each.value
}
