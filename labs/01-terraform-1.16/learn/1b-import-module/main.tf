# Lesson 1b — the SAME import, but inside the module that owns the resource.
terraform {
  required_providers {
    random = { source = "hashicorp/random", version = ">= 3.6" }
  }
}

module "app" {
  source = "./modules/app"
}

output "port" {
  value = module.app.port
}
