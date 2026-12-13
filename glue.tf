
resource "aws_glue_catalog_database" "daily_activity" {
  provider    = aws.target
  name        = local.glue_database_name
  description = "Data catalog for normalized activities"

  depends_on = [local.target_account_dependency]
}

resource "aws_glue_catalog_table" "daily_activity" {
  provider      = aws.target
  name          = local.glue_table_name
  database_name = aws_glue_catalog_database.daily_activity.name
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    EXTERNAL                 = "TRUE"
    "skip.header.line.count" = "1"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.daily_activity.bucket}/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"

    ser_de_info {
      name                  = "${var.project_name}_csv"
      serialization_library = "org.apache.hadoop.hive.serde2.OpenCSVSerde"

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
    local.target_account_dependency
  ]
}
