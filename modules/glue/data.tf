data "aws_glue_catalog_table" "table_info" {
  name          = var.glue_job.name
  database_name = var.glue_job.glue_db_name
}

data "aws_s3_bucket" "glue_scripts_bucket_name" {
  bucket = var.glue_script_bucket_name
}

data "aws_s3_bucket" "glue_output_bucket_name" {
  bucket = var.glue_output_bucket_name
}

data "aws_s3_bucket" "glue_temp_bucket_name" {
  bucket = var.glue_temp_bucket_name
}

data "aws_glue_catalog_table" "depend_on_tables" {
  for_each      = { for table in var.glue_job.depending_on_tables : table.table => table }
  name          = each.value.table
  database_name = each.value.database
}