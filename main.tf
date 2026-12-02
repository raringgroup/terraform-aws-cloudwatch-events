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

resource "aws_cloudwatch_event_rule" "event_rule" {
  count          = module.eventbridge_context.enabled ? 1 : 0
  name           = module.eventbridge_context.id
  description    = var.cloudwatch_event_rule_description != "" ? var.cloudwatch_event_rule_description : module.eventbridge_context.id_full
  event_bus_name = var.source_event_bus_name
  event_pattern  = jsonencode(var.cloudwatch_event_rule_pattern)

  tags = module.context.tags
}

resource "aws_cloudwatch_event_target" "event_target" {
  count = module.eventbridge_context.enabled ? 1 : 0

  rule           = try(aws_cloudwatch_event_rule.event_rule[0].name, "")
  target_id      = var.cloudwatch_event_target_id
  arn            = var.cloudwatch_event_target_arn
  role_arn       = var.cloudwatch_event_target_role_arn
  event_bus_name = var.target_event_bus_name
}

