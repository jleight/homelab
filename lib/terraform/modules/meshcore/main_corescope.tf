locals {
  # The broker's 1Password item has a tcp:// URL; CoreScope wants mqtt://.
  corescope_mqtt_url = replace(data.onepassword_item.corescope_mqtt.url, "/^tcp:/", "mqtt:")

  # Only the parts of config.json that are secret or computed elsewhere. The
  # rest is committed next to the manifests, and an init container merges
  # this over it.
  corescope_config = jsonencode({
    apiKey = random_password.corescope_api_key.result

    webSocket = {
      trustedProxies = [
        module.ipam.nodes.v4_cidr,
        module.ipam.nodes.v6_cidr,
        module.ipam.resources.pods,
        module.ipam.resources.services
      ]
    }

    mqttSources = [
      {
        name     = "vernemq"
        broker   = local.corescope_mqtt_url
        username = data.onepassword_item.corescope_mqtt.username
        password = data.onepassword_item.corescope_mqtt.password
        topics = [
          "meshcore/+/+/packets",
          "meshcore/#"
        ]
      }
    ]
  })
}

resource "random_password" "corescope_api_key" {
  length  = 32
  special = false
}

resource "kubernetes_secret_v1" "corescope_config" {
  metadata {
    namespace = module.namespace.name
    name      = "corescope-config"
  }

  data = {
    "config.json" = local.corescope_config
  }
}

# Values Flux substitutes into the manifests before applying them.
resource "kubernetes_config_map_v1" "corescope_subst" {
  metadata {
    namespace = module.namespace.name
    name      = "corescope-subst"
  }

  data = {
    backup_storage_class = var.corescope.backup_storage_class

    config_secret   = kubernetes_secret_v1.corescope_config.metadata[0].name
    config_checksum = "sha256:${sha256(local.corescope_config)}"

    gateway_parent_refs = jsonencode(var.corescope.gateway_refs)
    gateway_hostnames   = jsonencode(var.corescope.gateway_hostnames)
  }
}
