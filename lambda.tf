# Toggl Lambda Function
# NOTE: Please make sure that you've finished run `npm run build`
data "archive_file" "toggl_app" {
  type        = "zip"
  source_dir  = "lambda/toggl/dist"
  output_path = "toggl.zip"
}

# Read Parameter Store values using data source
# This allows reading manually updated values without Terraform managing them
data "aws_ssm_parameter" "slack_webhook_url" {
  name = aws_ssm_parameter.slack_webhook_url.name
}

data "aws_ssm_parameter" "slack_mention_user_id" {
  name = aws_ssm_parameter.slack_mention_user_id.name
}

data "aws_ssm_parameter" "toggl_api_token" {
  name = aws_ssm_parameter.toggl_api_token.name
}

data "aws_ssm_parameter" "toggl_workspace_id" {
  name = aws_ssm_parameter.toggl_workspace_id.name
}

data "aws_ssm_parameter" "toggl_project_id_study" {
  name = aws_ssm_parameter.toggl_project_id_study.name
}

data "aws_ssm_parameter" "toggl_project_id_work" {
  name = aws_ssm_parameter.toggl_project_id_work.name
}

data "aws_ssm_parameter" "toggl_timer_url_study" {
  name = aws_ssm_parameter.toggl_timer_url_study.name
}

data "aws_ssm_parameter" "toggl_timer_url_work" {
  name = aws_ssm_parameter.toggl_timer_url_work.name
}

resource "aws_lambda_function" "toggl_app" {
  filename         = data.archive_file.toggl_app.output_path
  function_name    = "${var.project}-toggl"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda.handler"
  runtime          = "nodejs22.x"
  source_code_hash = data.archive_file.toggl_app.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      SLACK_WEBHOOK_URL      = data.aws_ssm_parameter.slack_webhook_url.value
      SLACK_MENTION_USER_ID  = data.aws_ssm_parameter.slack_mention_user_id.value
      TOGGL_API_TOKEN        = data.aws_ssm_parameter.toggl_api_token.value
      TOGGL_WORKSPACE_ID     = data.aws_ssm_parameter.toggl_workspace_id.value
      TOGGL_PROJECT_ID_STUDY = data.aws_ssm_parameter.toggl_project_id_study.value
      TOGGL_PROJECT_ID_WORK  = data.aws_ssm_parameter.toggl_project_id_work.value
      TOGGL_TIMER_URL_STUDY  = data.aws_ssm_parameter.toggl_timer_url_study.value
      TOGGL_TIMER_URL_WORK   = data.aws_ssm_parameter.toggl_timer_url_work.value
    }
  }

  depends_on = [aws_cloudwatch_log_group.toggl_lambda_log_group]
}

resource "aws_cloudwatch_log_group" "toggl_lambda_log_group" {
  name              = "/aws/lambda/${var.project}-toggl"
  retention_in_days = 14
}

# Lambda Function URL for Soracom Funk
resource "aws_lambda_function_url" "toggl_app_url" {
  function_name      = aws_lambda_function.toggl_app.function_name
  authorization_type = "NONE"
}
