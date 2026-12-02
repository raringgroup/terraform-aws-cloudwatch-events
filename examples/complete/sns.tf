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
##  examples/complete/sns.tf
##
##  SNS topic and KMS key used as the event target.
## ----------------------------------------------------------------------------

module "example_sns_kms_key" {
  source  = "git::https://github.com/raringgroup/terraform-aws-kms-key.git?ref=v0.1.0"
  context = module.example_context.self

  attributes               = ["sns"]
  alias                    = ""
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 9
  key_usage                = "ENCRYPT_DECRYPT"
  multi_region             = false
}

module "sns" {
  source  = "git::https://github.com/raringgroup/terraform-aws-sns-topic.git?ref=v0.1.0"
  context = module.example_context.self

  kms_master_key_id = module.example_sns_kms_key.key_id
}
