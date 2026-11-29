terraform {
  source = "${get_parent_terragrunt_dir()}/../modules//meshcore"
}

include {
  path = find_in_parent_folders("root.hcl")
}

dependency "k8s_storage" {
  config_path = "../k8s/storage"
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
  }
}
