resource "aws_backup_vault" "primary" {
  name          = "bootcamp-${var.student_name}-vault"
  force_destroy = true
}

resource "aws_backup_vault" "dr" {
  provider      = aws.dr
  name          = "bootcamp-${var.student_name}-dr-vault"
  force_destroy = true
}

data "aws_iam_policy_document" "backup_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup" {
  name               = "bootcamp-${var.student_name}-backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume.json
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_backup_plan" "daily" {
  name = "bootcamp-${var.student_name}-daily"

  rule {
    rule_name         = "daily-7d"
    target_vault_name = aws_backup_vault.primary.name
    schedule          = "cron(0 5 * * ? *)" # Daily 05:00 UTC

    lifecycle {
      delete_after = 7
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.dr.arn
      lifecycle {
        delete_after = 7
      }
    }
  }
}

resource "aws_backup_selection" "daily" {
  name         = "bootcamp-daily-tag"
  plan_id      = aws_backup_plan.daily.id
  iam_role_arn = aws_iam_role.backup.arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "daily"
  }
}