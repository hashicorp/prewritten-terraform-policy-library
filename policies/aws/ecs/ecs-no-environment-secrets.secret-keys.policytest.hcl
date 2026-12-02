# Copyright IBM Corp. 2026

policytest {
  targets = ["ecs-no-environment-secrets.policy.hcl"]
}

inputs {
  secret_keys = ["DB_PASSWORD", "API_TOKEN"]
}

# PASS: a variable from the default list is allowed when it is not in the custom list
resource "aws_ecs_task_definition" "pass_default_key_not_in_custom_list" {
  attrs = {
    family = "test-task"
    container_definitions = <<EOT
[
  {
    "name": "app",
    "image": "nginx:latest",
    "essential": true,
    "environment": [{ "name": "AWS_ACCESS_KEY_ID", "value": "x" }]
  }
]
EOT
  }
}

# FAIL: first listed key is used as an environment variable
resource "aws_ecs_task_definition" "fail_first_custom_key" {
  expect_failure = true
  attrs = {
    family = "test-task"
    container_definitions = <<EOT
[
  {
    "name": "app",
    "image": "nginx:latest",
    "essential": true,
    "environment": [{ "name": "DB_PASSWORD", "value": "x" }]
  }
]
EOT
  }
}

# FAIL: second listed key is used as an environment variable
resource "aws_ecs_task_definition" "fail_second_custom_key" {
  expect_failure = true
  attrs = {
    family = "test-task"
    container_definitions = <<EOT
[
  {
    "name": "app",
    "image": "nginx:latest",
    "essential": true,
    "environment": [{ "name": "API_TOKEN", "value": "x" }]
  }
]
EOT
  }
}
