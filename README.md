# terraform-aws-etl

A Terraform module for AWS Glue ETL. One `glue_jobs` map describes every job you want, and the module creates the buckets, Glue databases, catalogue tables, IAM, jobs and schedules to run them.

## What it creates

| Submodule | Resources |
| --- | --- |
| `modules/s3` | Three buckets — scripts, temp, and the data-lake output — plus upload of the job scripts and shared helper files. Optional, via `create_s3_buckets`. |
| `modules/database` | One Glue database per distinct `glue_db_name`, deduplicated across jobs so several jobs can share a database. |
| `modules/catalogue` | Glue catalogue tables for each job, including the schema definition. |
| `modules/glue` | The Glue job itself, its IAM role and policy, CloudWatch log configuration, and an EventBridge schedule trigger. |

Bucket names are derived from `s3_buckets_prefix` and `environment`:

```
<prefix>-glue-scripts-<env>     job scripts and helper files
<prefix>-glue-temp-<env>        Glue scratch space
<prefix>-data-lake-<env>        job output
```

## Usage

```hcl
module "etl" {
  source = "github.com/ronnie1608/terraform-aws-etl"

  aws_account_id    = var.aws_account_id
  environment       = "dev"
  team              = "data-platform"
  repository        = "my-etl-jobs"
  s3_buckets_prefix = "acme"

  glue_helpers_path = "${path.module}/glue/helpers"
  glue_helpers      = fileset("${path.module}/glue/helpers", "*.py")

  glue_jobs = {
    daily_sales = {
      name          = "daily-sales"
      glue_db_name  = "sales"
      main_file_name = "daily_sales.py"
      local_path    = "${path.module}/glue/jobs"
      input_path    = "s3://source-bucket/sales/"
      output_path   = "s3://acme-data-lake-dev/sales/"
      schedule      = "cron(0 2 * * ? *)"
      # ... see variables.tf for the full object
    }
  }
}
```

The `glue_jobs` object type is deliberately explicit — every Glue setting is named rather than hidden behind defaults, so a job's configuration is readable in one place. See `variables.tf` for the full list; it covers worker type and count, Glue version, Python version, auto-scaling, job bookmarks, Spark UI, job insights, continuous logging, the parquet-optimised committer, PII marking, timeouts and table dependencies.

## Notes

- **`aws_account_id` is a required input.** ARNs in `modules/glue/iam.tf` are built from it rather than from `data.aws_caller_identity`, working around a Terraform issue with IAM policy evaluation.
- **`create_s3_buckets = false`** lets the module attach to buckets that already exist, for environments where storage is managed separately.
- Region defaults to `eu-west-1`.
- Glue databases are deduplicated across jobs, so several jobs can write into one database without a name collision.

## Requirements

Terraform and the AWS provider — see `providers.tf`. No external module dependencies.
