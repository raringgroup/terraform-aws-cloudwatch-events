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

output "aws_cloudwatch_event_rule_id" {
  description = "The name of the rule"
  value       = try(aws_cloudwatch_event_rule.event_rule[0].id, "")
}

output "aws_cloudwatch_event_rule_arn" {
  description = "The Amazon Resource Name (ARN) of the rule."
  value       = try(aws_cloudwatch_event_rule.event_rule[0].arn, "")
}

output "aws_cloudwatch_event_rule_name" {
  description = "The name of the rule (null when the module is disabled)."
  value       = one(aws_cloudwatch_event_rule.event_rule[*].name)
}

output "aws_cloudwatch_event_target_id" {
  description = "The unique target assignment id (null when the module is disabled)."
  value       = one(aws_cloudwatch_event_target.event_target[*].target_id)
}
