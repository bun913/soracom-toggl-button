# Lambda Function Information
output "lambda_function_arn" {
  description = "ARN of the Toggl Lambda function"
  value       = aws_lambda_function.toggl_app.arn
}

output "lambda_function_name" {
  description = "Name of the Toggl Lambda function"
  value       = aws_lambda_function.toggl_app.function_name
}

output "lambda_function_url" {
  description = "Function URL for the Toggl Lambda (if needed)"
  value       = aws_lambda_function_url.toggl_app_url.function_url
}

# Soracom Funk IAM Role Information
output "soracom_funk_role_arn" {
  description = "ARN of the Soracom Funk IAM Role (use this in Soracom Funk configuration)"
  value       = aws_iam_role.soracom_funk_role.arn
}

output "soracom_funk_role_name" {
  description = "Name of the Soracom Funk IAM Role"
  value       = aws_iam_role.soracom_funk_role.name
}

output "soracom_external_id" {
  description = "External ID for Soracom Funk (use this when configuring Soracom)"
  value       = random_string.soracom_external_id.result
  sensitive   = true
}

# Parameter Store Information
output "parameter_store_paths" {
  description = "Parameter Store paths (update these values manually after apply)"
  value = {
    slack_webhook_url      = aws_ssm_parameter.slack_webhook_url.name
    slack_mention_user_id  = aws_ssm_parameter.slack_mention_user_id.name
    toggl_api_token        = aws_ssm_parameter.toggl_api_token.name
    toggl_workspace_id     = aws_ssm_parameter.toggl_workspace_id.name
    toggl_project_id_study = aws_ssm_parameter.toggl_project_id_study.name
    toggl_project_id_work  = aws_ssm_parameter.toggl_project_id_work.name
    toggl_timer_url_study  = aws_ssm_parameter.toggl_timer_url_study.name
    toggl_timer_url_work   = aws_ssm_parameter.toggl_timer_url_work.name
  }
}
