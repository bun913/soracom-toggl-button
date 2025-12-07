# Soracom Parameters
resource "aws_ssm_parameter" "soracom_external_id" {
  name  = "/${var.project}/soracom/external-id"
  type  = "SecureString"
  value = "DUMMY_EXTERNAL_ID"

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
