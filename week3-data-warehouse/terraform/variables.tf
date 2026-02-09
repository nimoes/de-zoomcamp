variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

variable "location" {
  description = "Location for GCS and BigQuery (multi-region)"
  type        = string
  default     = "US"
}

variable "bq_dataset_name" {
  description = "BigQuery dataset name"
  type        = string
  default     = "week3_taxi_data"
}
