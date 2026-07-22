output "glue_db_name" {
  description = "Glue Database name"
  value       = aws_glue_catalog_database.iot-core-raw.name
}