resource "aws_glue_catalog_database" "iot-core-raw" {
  name = var.glue_db_name

  tags = var.common_tags
}