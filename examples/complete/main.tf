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
##  examples/complete/main.tf
##
##  Resources created by this module.
## ----------------------------------------------------------------------------

module "example_context" {
  # Modified from upstream: uses the Raring Group context module instead of the upstream registry module.
  source     = "git::https://github.com/raringgroup/terraform-null-context.git?ref=v0.1.0"
  context    = module.context.self
  enabled    = module.context.enabled
  attributes = []
}

module "cloudwatch_event" {
  source  = "../../"
  context = module.example_context.self

  cloudwatch_event_rule_pattern = {
    source      = ["aws.health"],
    detail-type = ["AWS Health Event"],
    detail = {
      service           = ["EC2"],
      eventTypeCategory = ["issue"]
    }
  }
  cloudwatch_event_rule_description = "This is event rule description."
  cloudwatch_event_target_arn       = module.sns.sns_topic_arn
}
