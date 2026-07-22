output "glue_table_name" {
  description = "Glue Database name"
  value       = aws_glue_catalog_table.aws_glue_catalog_table.name
}