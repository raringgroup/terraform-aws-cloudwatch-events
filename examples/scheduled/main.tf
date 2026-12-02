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
##  examples/scheduled/main.tf
##
##  A scheduled rule with a rate expression that invokes a Lambda function.
## ----------------------------------------------------------------------------

## Lambda function the rule invokes
data "archive_file" "lambda" {
  type        = "zip"
  output_path = "${path.module}/lambda.zip"

  source {
    filename = "index.py"
    content  = <<-EOT
      def handler(event, context):
          print(event)
          return {"ok": True}
    EOT
  }
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda" {
  name               = module.context.id
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
  tags               = module.context.tags
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "scheduled" {
  function_name    = module.context.id
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.12"
  handler          = "index.handler"
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
  tags             = module.context.tags
}


## Scheduled rule: no event pattern, just a schedule
module "schedule" {
  source  = "../.."
  context = module.context.self

  cloudwatch_event_rule_schedule_expression = "rate(5 minutes)"
  cloudwatch_event_rule_description         = "Invoke the example function every five minutes."

  cloudwatch_event_target_arn = aws_lambda_function.scheduled.arn
  cloudwatch_event_target_retry_policy = {
    maximum_event_age_in_seconds = 3600
    maximum_retry_attempts       = 3
  }
}

resource "aws_lambda_permission" "events" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.scheduled.function_name
  principal     = "events.amazonaws.com"
  source_arn    = module.schedule.aws_cloudwatch_event_rule_arn
}
