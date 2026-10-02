# Experiment 2 — lifecycle { destroy = false } (new in 1.16, #38784).
# "Resources with destroy set to false will be removed from state instead of destroyed."
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = ">= 2.6" }
  }
}

resource "local_file" "keep" {
  filename = "${path.module}/out/keep.txt"
  content  = "I should survive terraform destroy.\n"
  lifecycle {
    destroy = false
  }
}

resource "local_file" "normal" {
  filename = "${path.module}/out/normal.txt"
  content  = "I will be deleted by terraform destroy.\n"
}
