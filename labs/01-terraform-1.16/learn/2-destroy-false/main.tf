# Lesson 2 — lifecycle { destroy = false }: "forget me, don't delete me".
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = ">= 2.6" }
  }
}


resource "local_file" "normal" {
  filename = "${path.module}/out/normal.txt"
  content  = "I will be deleted by terraform destroy.\n"
}

removed {
  from = local_file.keep
  lifecycle {
    destroy = false
  }
}

