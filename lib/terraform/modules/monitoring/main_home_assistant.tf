data "onepassword_item" "home_assistant" {
  count = local.enabled ? 1 : 0

  vault = data.onepassword_vault.this[0].uuid
  title = "Home Assistant - Metrics"
}

locals {
  home_assistant_fields = local.enabled ? {
    for f in flatten(data.onepassword_item.home_assistant[0].section[*].field) : f.label => f.value
  } : {}

  home_assistant_access_token = lookup(local.home_assistant_fields, "prometheus", null)
}

# Read by the home-assistant VMPodScrape.
resource "kubernetes_secret_v1" "home_assistant_metrics" {
  count = local.enabled ? 1 : 0

  metadata {
    namespace = module.namespace.name
    name      = "home-assistant-metrics"
  }

  data = {
    token = local.home_assistant_access_token
  }

  lifecycle {
    precondition {
      condition     = local.home_assistant_access_token != null
      error_message = "The \"Home Assistant - Metrics\" 1Password item needs a \"prometheus\" field."
    }
  }
}
