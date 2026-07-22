locals {
  schema = jsondecode(file("${var.glue_job.schema_path}/${var.glue_job.schema_filename}"))
}

resource "aws_glue_catalog_table" "aws_glue_catalog_table" {
  name          = var.glue_job.name
  database_name = var.glue_job.glue_db_name

  table_type = "EXTERNAL_TABLE"

  open_table_format_input {
    iceberg_input {
      metadata_operation = "CREATE"
    }
  }

  storage_descriptor {
    location = var.glue_job.output_path

    dynamic "columns" {
      for_each = local.schema
      content {
        name    = columns.key
        type    = columns.value.type
        comment = columns.value.description
      }
    }
  }
}