locals {
  activity_timestamps_view_sql = <<-SQL
    SELECT
        activity,
        CAST(date_parse("date", '%Y-%m-%d') AS DATE) AS activity_date,
        date_parse(
            CONCAT("date", ' ', start_time),
            '%Y-%m-%d %H:%i'
        ) AS start_dt,
        date_parse(
            CONCAT("date", ' ', end_time),
            '%Y-%m-%d %H:%i'
        ) AS end_dt
    FROM "${aws_glue_catalog_database.daily_activity.name}"."${aws_glue_catalog_table.daily_activity.name}"
    WHERE start_time <> ''
      AND end_time <> ''
  SQL
}

resource "aws_glue_catalog_database" "daily_activity" {
  provider    = aws.target
  name        = local.glue_database_name
  description = "Data catalog for normalized activities"

  depends_on = [
    local.target_account_dependency
  ]
}

resource "aws_glue_catalog_table" "daily_activity" {
  provider      = aws.target
  name          = local.glue_table_name
  database_name = aws_glue_catalog_database.daily_activity.name
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL = "TRUE"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.daily_activity.bucket}/"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      name                  = "${var.project_name}_parquet"
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"

      parameters = {
        separatorChar = ","
        quoteChar     = "\""
        escapeChar    = "\\"
      }
    }

    columns {
      name = "date"
      type = "string"
    }

    columns {
      name = "start_time"
      type = "string"
    }

    columns {
      name = "end_time"
      type = "string"
    }

    columns {
      name = "activity"
      type = "string"
    }
  }

  depends_on = [
    aws_s3_object.daily_activity,
    aws_lakeformation_resource.daily_activity,
    local.target_account_dependency
  ]
}

resource "aws_glue_connection" "daily_activity_view_validation" {
  provider = aws.target

  name            = var.athena_view_validation_connection_name
  connection_type = "VIEW_VALIDATION_ATHENA"

  connection_properties = {
    WORKGROUP_NAME = local.athena_workgroup_name
  }
}

resource "aws_glue_catalog_table" "activity_timestamps_view" {
  provider = aws.target

  name          = "activity_timestamps_view"
  database_name = aws_glue_catalog_database.daily_activity.name

  table_type = "VIRTUAL_VIEW"

  view_definition {
    definer = "arn:aws:iam::${var.target_account_id}:role/${var.athena_execution_role_name}"

    is_protected = true

    representations {
      dialect               = "ATHENA"
      dialect_version       = "3"
      validation_connection = aws_glue_connection.daily_activity_view_validation.name

      view_original_text = local.activity_timestamps_view_sql

    }
  }

  depends_on = [
    aws_glue_catalog_table.daily_activity,
    aws_glue_connection.daily_activity_view_validation,
    aws_lakeformation_permissions.view_definer_select,
    aws_lakeformation_permissions.view_definer_database
  ]
}
