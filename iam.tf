### Lambda Execution Role
resource "aws_iam_role" "lambda_role" {
  name               = "${var.project}-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "${var.project}-lambda-policy"
  path        = "/"
  description = "${var.project} Lambda Policy for CloudWatch Logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

### Soracom Funk Invocation Role
resource "aws_iam_role" "soracom_funk_role" {
  name               = "${var.project}-soracom-funk-role"
  assume_role_policy = data.aws_iam_policy_document.soracom_funk_assume_role.json

  lifecycle {
    ignore_changes = [assume_role_policy]
  }
}

data "aws_iam_policy_document" "soracom_funk_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::762707677580:root"]
    }
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [data.aws_ssm_parameter.soracom_external_id.value]
    }
  }
}

resource "aws_iam_policy" "soracom_funk_policy" {
  name        = "${var.project}-soracom-funk-policy"
  path        = "/"
  description = "${var.project} Soracom Funk Policy to invoke Lambda"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "lambda:InvokeFunction"
        ]
        Effect = "Allow"
        Resource = [
          aws_lambda_function.toggl_app.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "soracom_funk_policy" {
  role       = aws_iam_role.soracom_funk_role.name
  policy_arn = aws_iam_policy.soracom_funk_policy.arn
}
