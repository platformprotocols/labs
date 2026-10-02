# Lesson 1a — an import block in the ROOT module. Works on 1.14 and 1.16.
# Pretend a port number, 15390, was handed out long ago by someone else.
# The import says: "that existing value IS this resource — adopt it, don't make a new one."
terraform {
  required_providers {
    random = { source = "hashicorp/random", version = ">= 3.6" }
  }
}

import {
  to = random_integer.port
  id = "15390,1,50000" # random_integer import ID: "<value>,<min>,<max>"
}

resource "random_integer" "port" {
  min = 1
  max = 50000
}

output "port" {
  value = random_integer.port.result
}
