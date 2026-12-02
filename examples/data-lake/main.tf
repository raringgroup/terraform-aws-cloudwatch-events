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
##  examples/data-lake/main.tf
##
##  Custom event bus, Firehose delivery stream and a rule that sends every event to it with an input transformer, a dead-letter queue and a retry policy.
## ----------------------------------------------------------------------------

data "aws_caller_identity" "current" {}

## Event bus
resource "aws_cloudwatch_event_bus" "lake" {
  name = module.context.id
  tags = module.context.tags
}


## Data lake storage and Firehose delivery stream
resource "aws_s3_bucket" "lake" {
  bucket        = module.context.id
  force_destroy = true
  tags          = module.context.tags
}

resource "aws_s3_bucket_public_access_block" "lake" {
  bucket                  = aws_s3_bucket.lake.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_iam_policy_document" "firehose_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "firehose" {
  statement {
    actions = [
      "s3:AbortMultipartUpload",
      "s3:GetBucketLocation",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
      "s3:PutObject",
    ]
    resources = [aws_s3_bucket.lake.arn, "${aws_s3_bucket.lake.arn}/*"]
  }
}

resource "aws_iam_role" "firehose" {
  name               = "${module.context.id}-firehose"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume.json
  tags               = module.context.tags
}

resource "aws_iam_role_policy" "firehose" {
  name   = "s3-delivery"
  role   = aws_iam_role.firehose.id
  policy = data.aws_iam_policy_document.firehose.json
}

resource "aws_kinesis_firehose_delivery_stream" "lake" {
  name        = module.context.id
  destination = "extended_s3"
  tags        = module.context.tags

  extended_s3_configuration {
    role_arn            = aws_iam_role.firehose.arn
    bucket_arn          = aws_s3_bucket.lake.arn
    buffering_size      = 64
    buffering_interval  = 300
    prefix              = "events/"
    error_output_prefix = "errors/"
  }
}


## Role EventBridge assumes to write to Firehose
data "aws_iam_policy_document" "events_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "events_to_firehose" {
  statement {
    actions   = ["firehose:PutRecord", "firehose:PutRecordBatch"]
    resources = [aws_kinesis_firehose_delivery_stream.lake.arn]
  }
}

resource "aws_iam_role" "events" {
  name               = "${module.context.id}-events"
  assume_role_policy = data.aws_iam_policy_document.events_assume.json
  tags               = module.context.tags
}

resource "aws_iam_role_policy" "events" {
  name   = "firehose-put"
  role   = aws_iam_role.events.id
  policy = data.aws_iam_policy_document.events_to_firehose.json
}


## Dead-letter queue
## The source ARN uses a wildcard for the rule name: the rule comes from the module that needs this queue.
resource "aws_sqs_queue" "dlq" {
  name = "${module.context.id}-dlq"
  tags = module.context.tags
}

data "aws_iam_policy_document" "dlq" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.dlq.arn]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:events:${var.region}:${data.aws_caller_identity.current.account_id}:rule/${aws_cloudwatch_event_bus.lake.name}/*"]
    }
  }
}

resource "aws_sqs_queue_policy" "dlq" {
  queue_url = aws_sqs_queue.dlq.id
  policy    = data.aws_iam_policy_document.dlq.json
}


## Rule: every event on the custom bus goes to Firehose as flat JSON
module "data_lake_rule" {
  source  = "../.."
  context = module.context.self

  source_event_bus_name = aws_cloudwatch_event_bus.lake.name

  # Matches every event whose source starts with the empty string, which is all of them.
  cloudwatch_event_rule_pattern = {
    source = [{ prefix = "" }]
  }
  cloudwatch_event_rule_description = "Send every event on the bus to the data lake."

  cloudwatch_event_target_arn      = aws_kinesis_firehose_delivery_stream.lake.arn
  cloudwatch_event_target_role_arn = aws_iam_role.events.arn

  cloudwatch_event_target_input_transformer = {
    input_paths = {
      id          = "$.id"
      source      = "$.source"
      detail_type = "$.detail-type"
      time        = "$.time"
      account     = "$.account"
      region      = "$.region"
      detail      = "$.detail"
    }
    input_template = "{\"id\":<id>,\"source\":<source>,\"detail_type\":<detail_type>,\"time\":<time>,\"account\":<account>,\"region\":<region>,\"detail\":<detail>}"
  }

  cloudwatch_event_target_dead_letter_arn = aws_sqs_queue.dlq.arn
  cloudwatch_event_target_retry_policy = {
    maximum_event_age_in_seconds = 86400
    maximum_retry_attempts       = 185
  }

  depends_on = [aws_sqs_queue_policy.dlq, aws_iam_role_policy.events]
}
