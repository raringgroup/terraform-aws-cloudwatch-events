## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
## Copyright 2020-2024 Cloud Posse, LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
##
## Modified from upstream terraform-aws-cloudwatch-events (https://github.com/cloudposse/terraform-aws-cloudwatch-events) by Raring Group LLC.
## ----------------------------------------------------------------------------

module "eventbridge_context" {
  # Modified from upstream: uses the Raring Group context module instead of the upstream registry module.
  source = "git::https://github.com/raringgroup/terraform-null-context.git?ref=v0.1.0"

  id_length_limit = 64
  context         = module.context.self
  enabled         = module.context.enabled
  attributes      = []
}

## Rule
resource "aws_cloudwatch_event_rule" "event_rule" {
  count = module.eventbridge_context.enabled ? 1 : 0

  name                = module.eventbridge_context.id
  description         = var.cloudwatch_event_rule_description != "" ? var.cloudwatch_event_rule_description : module.eventbridge_context.id_full
  event_bus_name      = var.source_event_bus_name
  event_pattern       = var.cloudwatch_event_rule_pattern == null ? null : jsonencode(var.cloudwatch_event_rule_pattern)
  schedule_expression = var.cloudwatch_event_rule_schedule_expression
  state               = var.cloudwatch_event_rule_is_enabled ? "ENABLED" : "DISABLED"

  tags = module.context.tags

  lifecycle {
    precondition {
      condition     = var.cloudwatch_event_rule_pattern != null || var.cloudwatch_event_rule_schedule_expression != null
      error_message = "The rule needs an event pattern, a schedule expression or both: set cloudwatch_event_rule_pattern and/or cloudwatch_event_rule_schedule_expression."
    }
  }
}


## Target
resource "aws_cloudwatch_event_target" "event_target" {
  count = module.eventbridge_context.enabled ? 1 : 0

  rule           = one(aws_cloudwatch_event_rule.event_rule[*].name)
  target_id      = var.cloudwatch_event_target_id
  arn            = var.cloudwatch_event_target_arn
  role_arn       = var.cloudwatch_event_target_role_arn
  event_bus_name = var.target_event_bus_name
  input          = var.cloudwatch_event_target_input
  input_path     = var.cloudwatch_event_target_input_path

  dynamic "input_transformer" {
    for_each = var.cloudwatch_event_target_input_transformer == null ? [] : [var.cloudwatch_event_target_input_transformer]
    content {
      input_paths    = input_transformer.value.input_paths
      input_template = input_transformer.value.input_template
    }
  }

  dynamic "dead_letter_config" {
    for_each = var.cloudwatch_event_target_dead_letter_arn == null ? [] : [var.cloudwatch_event_target_dead_letter_arn]
    content {
      arn = dead_letter_config.value
    }
  }

  dynamic "retry_policy" {
    for_each = var.cloudwatch_event_target_retry_policy == null ? [] : [var.cloudwatch_event_target_retry_policy]
    content {
      maximum_event_age_in_seconds = retry_policy.value.maximum_event_age_in_seconds
      maximum_retry_attempts       = retry_policy.value.maximum_retry_attempts
    }
  }

  dynamic "sqs_target" {
    for_each = var.cloudwatch_event_target_sqs_message_group_id == null ? [] : [var.cloudwatch_event_target_sqs_message_group_id]
    content {
      message_group_id = sqs_target.value
    }
  }

  lifecycle {
    precondition {
      condition = length([
        for v in [
          var.cloudwatch_event_target_input,
          var.cloudwatch_event_target_input_path,
          var.cloudwatch_event_target_input_transformer,
        ] : v if v != null
      ]) <= 1
      error_message = "Set at most one of cloudwatch_event_target_input, cloudwatch_event_target_input_path and cloudwatch_event_target_input_transformer."
    }
  }
}
