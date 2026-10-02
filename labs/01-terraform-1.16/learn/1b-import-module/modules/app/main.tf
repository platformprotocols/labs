terraform {
  required_providers {
    random = { source = "hashicorp/random" }
  }
}

# Before 1.16 this block was only allowed in the root module.
import {
  to = random_integer.port
  id = "15390,1,50000"
}

resource "random_integer" "port" {
  min = 1
  max = 50000
}

output "port" {
  value = random_integer.port.result
}
