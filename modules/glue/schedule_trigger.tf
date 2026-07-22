resource "aws_glue_trigger" "job_trigger" {
  count    = var.glue_job.create_scheduler_rule ? 1 : 0
  name     = var.glue_job.name
  schedule = var.glue_job.schedule
  type     = "SCHEDULED"

  actions {
    job_name = aws_glue_job.glue_etl_job.name
  }
}