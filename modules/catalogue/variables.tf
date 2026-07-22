variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "glue_job" {
  description = "all potential configuration for a glue job"
  type = object({
    additional_python_modules    = list(string)
    contains_pii_data            = bool
    continuous_log_stream_prefix = string
    create_scheduler_rule        = bool
    depending_on_tables = list(object({
      database = string
      table    = string
    }))
    enable_auto_scaling                   = bool
    enable_continuous_cloudwatch_log      = bool
    enable_continuous_log_filter          = bool
    enable_glue_datacatalog               = bool
    enable_job_insights                   = bool
    enable_metrics                        = bool
    enable_s3_parquet_optimized_committer = bool
    enable_spark_ui                       = bool
    environment                           = string
    execution_class                       = string
    extra_files                           = string
    extra_py_files                        = list(string)
    main_file_name                        = string
    glue_db_name                          = string
    glue_version                          = string
    input_path                            = string
    jars                                  = string
    job_bookmark_option                   = string
    job_language                          = string
    local_path                            = string
    name                                  = string
    number_of_workers                     = number
    output_path                           = string
    other_file_names                      = list(string)
    python_version                        = string
    schedule                              = string
    schema_filename                       = string
    schema_path                           = string
    timeout                               = number
    worker_type                           = string
  })
}