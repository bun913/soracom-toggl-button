# Generate random External ID for Soracom Funk
resource "random_string" "soracom_external_id" {
  length  = 32
  special = false
}

# Slack Parameters
resource "aws_ssm_parameter" "slack_webhook_url" {
  name  = "/${var.project}/slack/webhook-url"
  type  = "SecureString"
  value = "DUMMY_WEBHOOK_URL"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "slack_mention_user_id" {
  name  = "/${var.project}/slack/mention-user-id"
  type  = "String"
  value = "Dummy"

  lifecycle {
    ignore_changes = [value]
  }
}

# Toggl Parameters
resource "aws_ssm_parameter" "toggl_api_token" {
  name  = "/${var.project}/toggl/api-token"
  type  = "SecureString"
  value = "DUMMY_VALUE_CHANGE_MANUALLY"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "toggl_workspace_id" {
  name  = "/${var.project}/toggl/workspace-id"
  type  = "String"
  value = "DUMMY_VALUE_CHANGE_MANUALLY"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "toggl_project_id_study" {
  name  = "/${var.project}/toggl/project-id-study"
  type  = "String"
  value = "Dummy"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "toggl_project_id_work" {
  name  = "/${var.project}/toggl/project-id-work"
  type  = "String"
  value = "Dummy"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "toggl_timer_url_study" {
  name  = "/${var.project}/toggl/timer-url-study"
  type  = "String"
  value = "https://track.toggl.com/timer/start"

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "toggl_timer_url_work" {
  name  = "/${var.project}/toggl/timer-url-work"
  type  = "String"
  value = "https://track.toggl.com/timer/start"

  lifecycle {
    ignore_changes = [value]
  }
}
