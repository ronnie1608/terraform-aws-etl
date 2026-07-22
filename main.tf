locals {
  common_tags = {
    Environment = var.environment,
    Repo        = var.repository,
    Team        = var.team
  }
  unique_glue_db_names = toset([
    for job_name, job in var.glue_jobs : job.glue_db_name if job.glue_db_name != null
  ])

  glue_temp_bucket_name   = "${var.s3_buckets_prefix}-glue-temp-${var.environment}"
  glue_script_bucket_name = "${var.s3_buckets_prefix}-glue-scripts-${var.environment}"
  glue_output_bucket_name = "${var.s3_buckets_prefix}-data-lake-${var.environment}"
}

module "s3" {
  source = "./modules/s3"

  environment = var.environment
  common_tags = local.common_tags

  create_s3_buckets = var.create_s3_buckets

  glue_temp_bucket_name   = local.glue_temp_bucket_name
  glue_script_bucket_name = local.glue_script_bucket_name
  glue_output_bucket_name = local.glue_output_bucket_name
  glue_jobs               = var.glue_jobs
  glue_helpers_path       = var.glue_helpers_path
  glue_helpers            = var.glue_helpers
}

module "glue_db" {
  for_each = local.unique_glue_db_names
  source   = "./modules/database"

  environment  = var.environment
  common_tags  = local.common_tags
  glue_db_name = each.value
}

module "glue_catalogue" {
  for_each = var.glue_jobs
  source   = "./modules/catalogue"

  glue_job = each.value

  depends_on = [module.glue_db]
}

module "glue_jobs" {
  for_each = var.glue_jobs
  source   = "./modules/glue"

  aws_account_id          = var.aws_account_id
  environment             = var.environment
  common_tags             = local.common_tags
  glue_temp_bucket_name   = local.glue_temp_bucket_name
  glue_script_bucket_name = local.glue_script_bucket_name
  glue_output_bucket_name = local.glue_output_bucket_name
  glue_job                = each.value

  depends_on = [module.s3, module.glue_catalogue]
}

