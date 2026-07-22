output "glue_job_name" {
  description = "Glue job name"
  value       = aws_glue_job.glue_etl_job.name
}

output "glue_job_arn" {
  description = "Glue job arn"
  value       = aws_glue_job.glue_etl_job.arn
}