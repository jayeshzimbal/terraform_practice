# terraform {
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = "~> 5.0"
#     }
#     archive = {
#       source  = "hashicorp/archive"
#       version = "~> 2.4"
#     }
#   }
# }


variable "alert_email" {
  type = string
}

variable "terraform_iam_username" {
  type    = string
  default = "terraform"
}

variable "tracked_resources" {
  type    = list(string)
  default = []
}

data "aws_caller_identity" "current" {}

# 1. SNS Topic + Email Subscription (confirm the email link after apply)
resource "aws_sns_topic" "drift_alerts" {
  name = "aws-console-drift-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.drift_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# 2. CloudTrail Trail (management events)
resource "aws_s3_bucket" "trail_logs" {
  bucket        = "tf-drift-trail-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

data "aws_iam_policy_document" "trail_bucket_policy" {
  statement {
    sid     = "AWSCloudTrailAclCheck"
    effect  = "Allow"
    actions = ["s3:GetBucketAcl"]
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
    resources = [aws_s3_bucket.trail_logs.arn]
  }

  statement {
    sid     = "AWSCloudTrailWrite"
    effect  = "Allow"
    actions = ["s3:PutObject"]
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
    resources = ["${aws_s3_bucket.trail_logs.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]
    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }
}

resource "aws_s3_bucket_policy" "trail_logs" {
  bucket = aws_s3_bucket.trail_logs.id
  policy = data.aws_iam_policy_document.trail_bucket_policy.json
}

resource "aws_cloudtrail" "audit" {
  name                          = "tf-drift-audit-trail"
  s3_bucket_name                = aws_s3_bucket.trail_logs.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true

  depends_on = [aws_s3_bucket_policy.trail_logs]
}

# 3. Package Lambda
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/handler.py"
  output_path = "${path.module}/lambda/handler.zip"
}

# 4. Lambda IAM Role + CloudWatch Logs + SNS Publish
resource "aws_iam_role" "drift_lambda_role" {
  name = "tf-drift-detector-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "drift_lambda_policy" {
  name = "tf-drift-detector-policy"
  role = aws_iam_role.drift_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = aws_sns_topic.drift_alerts.arn
      }
    ]
  })
}

# Explicit CloudWatch Log Group with retention (keeps costs near zero)
resource "aws_cloudwatch_log_group" "drift_lambda_logs" {
  name              = "/aws/lambda/tf-drift-detector"
  retention_in_days = 14
}

resource "aws_lambda_function" "drift_detector" {
  function_name    = "tf-drift-detector"
  role             = aws_iam_role.drift_lambda_role.arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 15

  environment {
    variables = {
      TERRAFORM_USER_NAME = var.terraform_iam_username
      SNS_TOPIC_ARN       = aws_sns_topic.drift_alerts.arn
      ALLOWED_RESOURCES   = join(",", var.tracked_resources)
    }
  }

  depends_on = [aws_cloudwatch_log_group.drift_lambda_logs]
}

# 5. EventBridge Rule catching AWS API calls from CloudTrail
resource "aws_cloudwatch_event_rule" "aws_api_changes" {
  name        = "capture-aws-api-changes"
  description = "Triggers Lambda on AWS API calls recorded by CloudTrail"

  event_pattern = jsonencode({
    "source"      = ["aws.ec2", "aws.s3", "aws.iam", "aws.rds", "aws.ecs", "aws.eks"],
    "detail-type" = ["AWS API Call via CloudTrail"]
  })
}

resource "aws_cloudwatch_event_target" "to_lambda" {
  rule      = aws_cloudwatch_event_rule.aws_api_changes.name
  target_id = "DriftLambda"
  arn       = aws_lambda_function.drift_detector.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.drift_detector.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.aws_api_changes.arn
}
