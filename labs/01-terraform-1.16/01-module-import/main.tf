# Experiment 1 — an import block INSIDE a child module (new in 1.16, #38352).
# Before 1.16, import blocks were only allowed in the root module.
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
