locals {
  archive_config = yamlencode({
    output          = "/data/raw"
    segmentInterval = "5m"
    healthAddr      = ":8080"

    brokers = [
      for name, b in var.archive.brokers : {
        name     = name
        url      = data.onepassword_item.broker[name].url
        username = data.onepassword_item.broker[name].username
        password = data.onepassword_item.broker[name].password
        topics   = b.topics
      }
    ]
  })
}

# The recorder's whole configuration, broker credentials included.
resource "kubernetes_secret_v1" "archive_recorder" {
  metadata {
    namespace = module.namespace.name
    name      = "archive-recorder"
  }

  data = {
    "recorder.yaml" = local.archive_config
  }
}

# Values Flux substitutes into the manifests before applying them.
resource "kubernetes_config_map_v1" "archive_subst" {
  metadata {
    namespace = module.namespace.name
    name      = "archive-subst"
  }

  data = {
    image           = "${module.namespace.registry_image_prefix}/archive"
    registry_secret = module.namespace.registry_secret_name

    storage_class = var.archive.storage_class

    recorder_secret   = kubernetes_secret_v1.archive_recorder.metadata[0].name
    recorder_checksum = "sha256:${sha256(local.archive_config)}"

    domain              = local.archive_web_domain
    gateway_parent_refs = jsonencode(var.archive.web.gateway_refs)
    web_secret          = kubernetes_secret_v1.archive_web.metadata[0].name
    web_checksum        = "sha256:${sha256(join("\n", [local.archive_web_users, local.archive_web_config]))}"
  }
}
