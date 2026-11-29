terraform {
  source = "${get_parent_terragrunt_dir()}/../modules//meshcore"
}

include {
  path = find_in_parent_folders("root.hcl")
}

dependency "k8s_storage" {
  config_path = "../k8s/storage"
}

dependency "k8s_ingress" {
  config_path = "../k8s/ingress"
}

inputs = {
  stack = "meshcore"

  archive = {
    storage_class = dependency.k8s_storage.outputs.backups_storage_class_name

    brokers = {
      wnymeshcore = {
        item = "VerneMQ - meshcore_archive"
      }
    }

    web = {
      gateway_refs   = dependency.k8s_ingress.outputs.public_https_refs
      gateway_domain = dependency.k8s_ingress.outputs.load_balancer_domain

      users = ["xerofait", "airin"]
    }
  }
}
