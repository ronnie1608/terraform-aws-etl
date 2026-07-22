locals {
  other_file_names_full_paths = var.glue_job.other_file_names != null ? [for filename in var.glue_job.other_file_names :
  "s3://${data.aws_s3_bucket.glue_scripts_bucket_name.id}/${var.glue_job.name}/${filename}"] : []

  all_extra_files = concat(
    var.glue_job.other_file_names != null ? local.other_file_names_full_paths : [],
    var.glue_job.extra_py_files != null ? var.glue_job.extra_py_files : []
  )
}


resource "aws_glue_job" "glue_etl_job" {
  name              = var.glue_job.name
  role_arn          = aws_iam_role.glue.arn
  glue_version      = var.glue_job.glue_version
  worker_type       = var.glue_job.worker_type
  number_of_workers = var.glue_job.number_of_workers
  execution_class   = var.glue_job.execution_class
  timeout           = var.glue_job.timeout

  default_arguments = {
    "--additional-python-modules" = var.glue_job.additional_python_modules != null ? join(",", var.glue_job.additional_python_modules) : null
    "--enable-auto-scaling"       = var.glue_job.enable_auto_scaling != null ? tostring(var.glue_job.enable_auto_scaling) : null
    "--enable-glue-datacatalog"   = var.glue_job.enable_glue_datacatalog != null ? tostring(var.glue_job.enable_glue_datacatalog) : null
    "--enable-metrics"            = var.glue_job.enable_metrics != null ? tostring(var.glue_job.enable_metrics) : null
    "--enable-spark-ui"           = var.glue_job.enable_spark_ui != null ? tostring(var.glue_job.enable_spark_ui) : null
    "--extra-files"               = var.glue_job.extra_files != null ? join(",", var.glue_job.extra_files) : null
    "--extra-jars"                = var.glue_job.jars != null ? var.glue_job.jars : null
    "--extra-py-files"            = local.all_extra_files != null ? join(",", local.all_extra_files) : null
    "--job-bookmark-option"       = var.glue_job.job_bookmark_option != null ? var.glue_job.job_bookmark_option : null
    "--job-language"              = var.glue_job.job_language != null ? var.glue_job.job_language : null
    "--spark-event-logs-path"     = "s3://${data.aws_s3_bucket.glue_temp_bucket_name.id}/spark-ui/${var.glue_job.name}/"
    "--TempDir"                   = "s3://${data.aws_s3_bucket.glue_temp_bucket_name.id}/temp/"


    "--enable-s3-parquet-optimized-committer" = var.glue_job.enable_s3_parquet_optimized_committer != null ? tostring(var.glue_job.enable_s3_parquet_optimized_committer) : null
    "--enable-continuous-cloudwatch-log"      = var.glue_job.enable_continuous_cloudwatch_log != null ? tostring(var.glue_job.enable_continuous_cloudwatch_log) : null
    "--enable-continuous-log-filter"          = var.glue_job.enable_continuous_log_filter != null ? tostring(var.glue_job.enable_continuous_log_filter) : null
    "--continuous-log-logStreamPrefix"        = var.glue_job.continuous_log_stream_prefix != null ? var.glue_job.continuous_log_stream_prefix : null

    # Iceberg
    "--datalake-formats" = "iceberg"
    "--conf"             = "spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions  --conf spark.sql.catalog.glue_catalog=org.apache.iceberg.spark.SparkCatalog  --conf spark.sql.catalog.glue_catalog.warehouse=${var.glue_job.output_path} --conf spark.sql.catalog.glue_catalog.catalog-impl=org.apache.iceberg.aws.glue.GlueCatalog  --conf spark.sql.catalog.glue_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO"

    # Environment variables
    "--datalake"      = data.aws_s3_bucket.glue_output_bucket_name.id
    "--environment"   = var.environment
    "--database_name" = var.glue_job.glue_db_name
    "--table_name"    = var.glue_job.name
    "--input_path"    = var.glue_job.input_path != null ? var.glue_job.input_path : null
    "--output_path"   = var.glue_job.output_path
  }

  command {
    python_version  = var.glue_job.python_version
    script_location = "s3://${data.aws_s3_bucket.glue_scripts_bucket_name.id}/${var.glue_job.name}/${var.glue_job.main_file_name}"
  }

  tags = merge(var.common_tags, {
    "Name" = var.glue_job.name
    },
  { contains-pii-data = var.glue_job.contains_pii_data })
}