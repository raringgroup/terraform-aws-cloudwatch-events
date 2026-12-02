# terraform-aws-cloudwatch-events

Terraform module that creates a CloudWatch Events (EventBridge) rule and one target. The rule can match an event pattern, run on a schedule, or both, and the target can carry an input transformer, a dead-letter queue and a retry policy.

Part of the [Raring Group](https://github.com/raringgroup) Terraform module library.

## Usage

```hcl
module "cloudwatch_event" {
  source = "git::https://github.com/raringgroup/terraform-aws-cloudwatch-events.git?ref=v0.2.0"

  context = module.context.self

  cloudwatch_event_rule_pattern = {
    source      = ["aws.health"]
    detail-type = ["AWS Health Event"]
  }
  cloudwatch_event_rule_description = "Forward AWS Health events"
  cloudwatch_event_target_arn       = aws_sns_topic.example.arn
}
```

Naming and tagging come from [`terraform-null-context`](https://github.com/raringgroup/terraform-null-context). Add `_context.tf` to the calling configuration and pass `context = module.context.self`. The context inputs (`enabled`, `namespace`, `environment`, `label_order`, ...) can also be set directly on the module block; they override the passed context.

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.3.0` |
| aws | `>= 5.45.0` |

## Examples

Each example is self-contained and calls the module with `source = "../../"`.

| Example | Scenario |
|---------|----------|
| [`complete`](examples/complete) | Event pattern rule that forwards AWS Health events to an SNS topic. |
| [`data-lake`](examples/data-lake) | Every event on a custom bus goes to a Firehose delivery stream through an input transformer, with a dead-letter queue and a 24 hour / 185 attempt retry policy. |
| [`scheduled`](examples/scheduled) | A `rate(5 minutes)` rule that invokes a Lambda function. |

## Inputs

All inputs from v0.1.0 keep their names, meaning and defaults. The inputs added in v0.2.0 are optional and default to `null`.

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `cloudwatch_event_rule_description` | Description of the rule. | `string` | `""` |
| `cloudwatch_event_rule_pattern` | Event pattern as an HCL value, encoded with `jsonencode`. Now optional: the rule needs a pattern, a schedule or both. | `any` | `null` |
| `cloudwatch_event_rule_schedule_expression` | **New.** `rate(...)` or `cron(...)`. Scheduled rules only run on the default event bus. | `string` | `null` |
| `cloudwatch_event_rule_is_enabled` | Sets the rule `state` to `ENABLED` or `DISABLED`. Before v0.2.0 this input was accepted but never applied. | `bool` | `true` |
| `source_event_bus_name` | Event bus the rule is created on. | `string` | `null` |
| `target_event_bus_name` | Event bus the target sends to. | `string` | `null` |
| `cloudwatch_event_target_arn` | ARN of the target. Required. | `string` | n/a |
| `cloudwatch_event_target_id` | Target id. | `string` | `null` |
| `cloudwatch_event_target_role_arn` | IAM role EventBridge assumes to call the target. | `string` | `null` |
| `cloudwatch_event_target_input` | **New.** Fixed JSON text sent instead of the event. | `string` | `null` |
| `cloudwatch_event_target_input_path` | **New.** JSONPath that selects part of the event. | `string` | `null` |
| `cloudwatch_event_target_input_transformer` | **New.** `{ input_paths = optional(map(string)), input_template = string }`. | `object` | `null` |
| `cloudwatch_event_target_dead_letter_arn` | **New.** SQS queue that receives undeliverable events. | `string` | `null` |
| `cloudwatch_event_target_retry_policy` | **New.** `{ maximum_event_age_in_seconds, maximum_retry_attempts }`, both optional. | `object` | `null` |
| `cloudwatch_event_target_sqs_message_group_id` | **New.** Message group id for an SQS FIFO queue target. | `string` | `null` |

Set at most one of `cloudwatch_event_target_input`, `cloudwatch_event_target_input_path` and `cloudwatch_event_target_input_transformer`. Plan fails when two or more are set, or when both the pattern and the schedule are `null`.

## Outputs

| Name | Description |
|------|-------------|
| `aws_cloudwatch_event_rule_id` | The rule id. Empty string when the module is disabled. |
| `aws_cloudwatch_event_rule_arn` | The rule ARN. Empty string when the module is disabled. |
| `aws_cloudwatch_event_rule_name` | **New.** The rule name. `null` when the module is disabled. |
| `aws_cloudwatch_event_target_id` | **New.** The target id. `null` when the module is disabled. |

## Limits

- The module creates one rule and one target per call. EventBridge allows up to 5 targets per rule by default. This module does not add more; call the module again, which creates another rule, when you need another target.
- The rule name comes from the context id and is limited to 64 characters.
- Scheduled rules (`cloudwatch_event_rule_schedule_expression`) only run on the default event bus.
- `maximum_event_age_in_seconds` is 60 to 86400 (24 hours). `maximum_retry_attempts` is 0 to 185.
- The target role needs permission to call the target; the dead-letter queue needs a policy that lets `events.amazonaws.com` send messages.
- **EventBridge Scheduler (`aws_scheduler_schedule`) is not covered by this module.** The `schedule_expression` input creates a classic scheduled EventBridge rule.

## Upgrading from v0.1.0

A v0.1.0 call plans with no changes. Notes:

- The rule now sets `state` explicitly. With the default `cloudwatch_event_rule_is_enabled = true` this is `ENABLED`, the same as before. A caller that passed `false` used to get an enabled rule and now gets a disabled one.
- The minimum Terraform version is now `1.3.0` (optional object attributes and preconditions).

## Versioning

Releases follow semantic versioning and are tagged `vX.Y.Z`. Pin `?ref=` to a tag.

## Contributing

Work happens on `develop` through feature branches and pull requests. See the Raring Group gitflow standards.

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Derived from [cloudposse/terraform-aws-cloudwatch-events](https://github.com/cloudposse/terraform-aws-cloudwatch-events), Copyright 2020-2024 Cloud Posse, LLC, under Apache-2.0. `_context.tf` is derived from [cloudposse/terraform-null-label](https://github.com/cloudposse/terraform-null-label), Copyright 2017-2020 Cloud Posse, LLC, under Apache-2.0.
