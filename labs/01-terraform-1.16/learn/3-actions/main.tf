# Lesson 3 — an action that checks a service right after it's created.
# The check reads a file called "status" in this folder: "pass" → check passes, anything else → fails.
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = ">= 2.6" }
  }
}

action "local_command" "health_check" {
  config {
    command   = "bash"
    arguments = ["-c", "if [ \"$(cat status 2>/dev/null)\" = pass ]; then echo 'health check passed'; else echo 'health check failed: service not ready' >&2; exit 1; fi"]
  }
}

resource "terraform_data" "service" {
  input = "v1"
  lifecycle {
    action_trigger {
      events  = [after_create]
      actions = [action.local_command.health_check]
      on_failure = taint   # ← NEW in 1.16 (halt | taint | continue). Uncomment in step 3d.
    }
  }
}

# Something that should only be built on a healthy service (think: an app on its database).
resource "terraform_data" "downstream" {
  input = terraform_data.service.output
}
