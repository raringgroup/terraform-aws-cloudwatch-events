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

variable "cloudwatch_event_rule_description" {
  type        = string
  description = "The description of the rule."
  default     = ""
}

variable "cloudwatch_event_rule_pattern" {
  type        = any
  description = "Event pattern described a HCL map which will be encoded as JSON with jsonencode function. See full documentation of CloudWatch Events and Event Patterns for details. http://docs.aws.amazon.com/AmazonCloudWatch/latest/DeveloperGuide/CloudWatchEventsandEventPatterns.html. Optional when cloudwatch_event_rule_schedule_expression is set; the rule needs a pattern, a schedule or both."
  default     = null
}

variable "cloudwatch_event_rule_schedule_expression" {
  type        = string
  description = "Schedule for the rule: rate(...) or cron(...). Scheduled rules only run on the default event bus. The rule needs a pattern, a schedule or both."
  default     = null
}

variable "cloudwatch_event_rule_is_enabled" {
  type        = bool
  description = "Whether the rule should be enabled. Sets the rule state to ENABLED or DISABLED."
  default     = true
}

variable "cloudwatch_event_target_id" {
  type        = string
  description = "The unique target assignment ID. If missing, will generate a random, unique id."
  default     = null
}

variable "cloudwatch_event_target_arn" {
  type        = string
  description = "The Amazon Resource Name (ARN) associated of the target."
}

variable "cloudwatch_event_target_role_arn" {
  type        = string
  description = "IAM role to be used for this target when the rule is triggered."
  default     = null
}

variable "source_event_bus_name" {
  type        = string
  description = "Source Eventbus Name."
  default     = null
}

variable "target_event_bus_name" {
  type        = string
  description = "Target Eventbus Name."
  default     = null
}

variable "cloudwatch_event_target_input" {
  type        = string
  description = "Valid JSON text passed to the target instead of the matched event. Set at most one of this, cloudwatch_event_target_input_path and cloudwatch_event_target_input_transformer."
  default     = null
}

variable "cloudwatch_event_target_input_path" {
  type        = string
  description = "JSONPath that selects part of the matched event to pass to the target. Set at most one of this, cloudwatch_event_target_input and cloudwatch_event_target_input_transformer."
  default     = null
}

variable "cloudwatch_event_target_input_transformer" {
  type = object({
    input_paths    = optional(map(string))
    input_template = string
  })
  description = "Input transformer for the target. input_paths maps variable names to JSONPath expressions; input_template is the text sent to the target, with <name> placeholders. Set at most one of this, cloudwatch_event_target_input and cloudwatch_event_target_input_path."
  default     = null
}

variable "cloudwatch_event_target_dead_letter_arn" {
  type        = string
  description = "ARN of an SQS queue that receives events the target could not be delivered to."
  default     = null
}

variable "cloudwatch_event_target_retry_policy" {
  type = object({
    maximum_event_age_in_seconds = optional(number)
    maximum_retry_attempts       = optional(number)
  })
  description = "Retry policy for the target. maximum_event_age_in_seconds is 60 to 86400 (24 hours); maximum_retry_attempts is 0 to 185."
  default     = null
}

variable "cloudwatch_event_target_sqs_message_group_id" {
  type        = string
  description = "Message group id for an SQS FIFO queue target. Leave null for any other target."
  default     = null
}
