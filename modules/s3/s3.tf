locals {
  script_bucket = var.create_s3_buckets ? aws_s3_bucket.glue_scripts[0].id : var.glue_script_bucket_name

  all_files = flatten([
    for job_key, job in var.glue_jobs : [
      for filename in job.other_file_names != null ? job.other_file_names : [] : {
        unique_key = "${job_key}-${filename}"
        bucket     = local.script_bucket
        key        = "${job.name}/${filename}"
        source     = "${job.local_path}/${filename}"
        etag       = filemd5("${job.local_path}/${filename}")
      }
    ]
  ])
}

##### S3 Bucket for Glue Scripts #####

resource "aws_s3_bucket" "glue_scripts" {
  count  = var.create_s3_buckets ? 1 : 0
  bucket = var.glue_script_bucket_name
  tags   = merge(var.common_tags, { Name = var.glue_script_bucket_name })
}

resource "aws_s3_object" "glue_script" {
  for_each = var.glue_jobs
  bucket   = local.script_bucket
  key      = "${each.value.name}/${each.value.main_file_name}"
  source   = "${each.value.local_path}/${each.value.main_file_name}"
  etag     = filemd5("${each.value.local_path}/${each.value.main_file_name}")
}

resource "aws_s3_object" "glue_extra_scripts" {
  for_each = { for file in local.all_files : file.unique_key => file }
  bucket   = each.value.bucket
  key      = each.value.key
  source   = each.value.source
  etag     = each.value.etag
}

resource "aws_s3_object" "glue_helpers" {
  for_each = var.glue_helpers
  bucket   = local.script_bucket
  key      = "/helpers/${each.value}"
  source   = "${var.glue_helpers_path}/${each.value}"
  etag     = filemd5("${var.glue_helpers_path}/${each.value}")
}

##### S3 Bucket for ETL Outputs #####

resource "aws_s3_bucket" "cg_data_lake" {
  count  = var.create_s3_buckets ? 1 : 0
  bucket = var.glue_output_bucket_name
  tags   = merge(var.common_tags, { Name = var.glue_output_bucket_name })
}

##### S3 Bucket for Glue Temp #####
resource "aws_s3_bucket" "glue_temp" {
  count  = var.create_s3_buckets ? 1 : 0
  bucket = var.glue_temp_bucket_name
  tags   = merge(var.common_tags, { Name = var.glue_temp_bucket_name })
}