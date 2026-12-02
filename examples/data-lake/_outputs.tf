## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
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
## ----------------------------------------------------------------------------
##
##  examples/data-lake/_outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "event_bus_name" {
  description = "Name of the custom event bus."
  value       = aws_cloudwatch_event_bus.lake.name
}

output "rule_name" {
  description = "Name of the rule."
  value       = module.data_lake_rule.aws_cloudwatch_event_rule_name
}

output "rule_arn" {
  description = "ARN of the rule."
  value       = module.data_lake_rule.aws_cloudwatch_event_rule_arn
}

output "target_id" {
  description = "Id of the Firehose target."
  value       = module.data_lake_rule.aws_cloudwatch_event_target_id
}
