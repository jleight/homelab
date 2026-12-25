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
      canada = {
        item = "MQTT Canada"
      }
    }

    web = {
      gateway_refs   = dependency.k8s_ingress.outputs.public_https_refs
      gateway_domain = dependency.k8s_ingress.outputs.load_balancer_domain

      users = ["xerofait", "airin"]

      archive = {
        description = "the Western New York area"

        time_zone = "America/New_York"
        region_time_zones = {
          YYZ = "America/Toronto"
        }

        # Default regions to display in the UI.
        default_regions = ["BUF", "ROC", "SYR"]

        # Names for codes that aren't airports, or better-known names for
        # ones that are.
        region_names = {
          test = "Test Region"
          YKF  = "Kitchener-Waterloo"
        }

        # Public is always included. Keyed channels read their key from the
        # named 1Password item's password, so it stays out of this repository.
        channels = [
          { name = "Meshcore716", item = "MeshCore Channel - Meshcore716" },
          { name = "#420" },
          { name = "#bot" },
          { name = "#bots" },
          { name = "#chat" },
          { name = "#coffee" },
          { name = "#east" },
          { name = "#emergency" },
          { name = "#food" },
          { name = "#fun" },
          { name = "#ham" },
          { name = "#hamradio" },
          { name = "#help" },
          { name = "#jokes" },
          { name = "#linux" },
          { name = "#meshcore" },
          { name = "#music" },
          { name = "#na" },
          { name = "#northeast" },
          { name = "#ny" },
          { name = "#onny" },
          { name = "#politics" },
          { name = "#prepper" },
          { name = "#pub1" },
          { name = "#public" },
          { name = "#skywarn" },
          { name = "#sports" },
          { name = "#tech" },
          { name = "#test" },
          { name = "#testing" },
          { name = "#toronto" },
          { name = "#us" },
          { name = "#wardriving" },
          { name = "#weather" },
          { name = "#wny" },
          { name = "#wx" }
        ]
      }
    }
  }

  corescope = {
    backup_storage_class = dependency.k8s_storage.outputs.backups_storage_class_name

    gateway_refs      = dependency.k8s_ingress.outputs.public_corescope_refs
    gateway_hostnames = dependency.k8s_ingress.outputs.public_corescope_hostnames
  }
}
