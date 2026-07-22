variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Dev, Test, Pre-Prod, Prod environment"
  type        = string
}

variable "common_tags" {
  description = "tags common across all resources"
  type        = map(string)
}

variable "glue_db_name" {
  description = "Glue database name"
  type        = string
}