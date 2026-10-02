# Lesson 0 — Terraform keeps a list (state). One file, managed by Terraform.
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = ">= 2.6" }
  }
}

resource "local_file" "hello" {
  filename = "${path.module}/out/hello.txt"
  content  = "hello, version 2\n"
}
