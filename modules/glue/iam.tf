locals {
  depending_on_tables_arns = [
    for table_info in var.glue_job.depending_on_tables : data.aws_glue_catalog_table.depend_on_tables[table_info.table].arn
  ]

  depending_on_database_arns = toset([
    for table_info in var.glue_job.depending_on_tables : "arn:aws:glue:eu-west-1:${var.aws_account_id}:database/${table_info.database}"
  ])

  depend_on_databases = tolist(local.depending_on_database_arns)
}

#------------ Glue IAM POLICY ------------#

resource "aws_iam_role" "glue" {
  name               = "${var.glue_job.name}_iam_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role_glue.json
  tags               = var.common_tags
}

resource "aws_iam_role_policy" "glue_policy" {
  name   = "${var.glue_job.name}_glue_policy"
  role   = aws_iam_role.glue.id
  policy = data.aws_iam_policy_document.glue_policy_document.json
}

data "aws_iam_policy_document" "glue_policy_document" {
  statement {
    effect = "Allow"

    actions = [
      "s3:Get*",
      "s3:List*",
    ]

    resources = ["arn:aws:s3:::*"] # TODO: to be replaced with specific resources. Glue job variable input bucket
  }
  statement {
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts"
    ]

    resources = [
      data.aws_s3_bucket.glue_output_bucket_name.arn,
      "${data.aws_s3_bucket.glue_output_bucket_name.arn}/*",
      data.aws_s3_bucket.glue_temp_bucket_name.arn,
      "${data.aws_s3_bucket.glue_temp_bucket_name.arn}/*"
    ]
  }
  statement {
    effect = "Allow"

    actions = [
      "glue:GetDatabase",
      "glue:GetDatabases",
      "glue:GetTable",
      "glue:GetTables",
      "glue:GetTable",
      "glue:GetPartitions"
    ]

    resources = concat(
      local.depending_on_tables_arns,
      local.depend_on_databases,
      [
        data.aws_glue_catalog_table.table_info.arn,
        "arn:aws:glue:eu-west-1:${var.aws_account_id}:catalog",
        "arn:aws:glue:eu-west-1:${var.aws_account_id}:database/${var.glue_job.glue_db_name}"
      ]
    )
  }
  statement {
    effect = "Allow"

    actions = [
      "glue:UpdateTable"
    ]

    resources = [
      data.aws_glue_catalog_table.table_info.arn,
      "arn:aws:glue:eu-west-1:${var.aws_account_id}:catalog",
      "arn:aws:glue:eu-west-1:${var.aws_account_id}:database/${var.glue_job.glue_db_name}"
    ]
  }
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = [
      "arn:aws:logs:eu-west-1:${var.aws_account_id}:log-group:/aws-glue/jobs/logs-v2:*",
      "arn:aws:logs:eu-west-1:${var.aws_account_id}:log-group:/aws-glue/jobs/output:*",
      "arn:aws:logs:eu-west-1:${var.aws_account_id}:log-group:/aws-glue/jobs/error:*",
      "arn:aws:logs:eu-west-1:${var.aws_account_id}:log-group:/aws-glue/iceberg-compaction/logs:*"
    ]
  }
  statement {

    effect = "Allow"
    actions = [
      "cloudwatch:PutMetricData"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "assume_role_glue" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}