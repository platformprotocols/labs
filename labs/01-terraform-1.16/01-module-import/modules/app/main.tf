terraform {
  required_providers {
    random = { source = "hashicorp/random" }
  }
}

# Adopt an existing value instead of generating a new one.
# random_integer import ID format: "<result>,<min>,<max>"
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
