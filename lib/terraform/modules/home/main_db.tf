module "database_cluster" {
  source = "../_registry/database_cluster"

  namespace          = module.namespace.name
  data_storage_class = var.database_storage_class
  memory_request     = "384Mi"

  managed_databases = {
    homeassistant = {}
  }
}
