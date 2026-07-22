variable "region" {
  description = "AWS region"
  default     = "eu-west-1"
}

variable "aws_account_id" {
  description = "The account number. This is used for a terraform bug workaround on IAM"
  type        = string
}

variable "environment" {
  description = "Dev, Test, Pre-Prod, Prod environment"
  type        = string
}

variable "team" {
  description = "Team responsible for the resources"
  type        = string
}

variable "repository" {
  description = "The repo where the code for the resources is stored"
  type        = string
}

variable "glue_jobs" {
  description = "all potential configuration for a glue job"
  type = map(object({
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
  }))
}

variable "create_s3_buckets" {
  description = "create s3 buckets or reuse existing ones"
  type        = bool
  default     = true
}

variable "s3_buckets_prefix" {
  description = "a prefix for the s3 bucket names, which must be globally unique"
  type        = string
  default     = "data"
}

variable "glue_helpers_path" {
  description = "path to the glue helpers"
  type        = string
}

variable "glue_helpers" {
  description = "a set of helper files for glue jobs"
  type        = set(string)
}