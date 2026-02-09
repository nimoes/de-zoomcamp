# ==============================================================================
# STEP 1: TERRAFORM CONFIGURATION BLOCK
# ==============================================================================
# PURPOSE: Define Terraform engine version and which provider plugins to download
# WHY FIRST: Terraform needs to know its own version requirements and which
#            provider plugins (AWS, GCP, Azure, etc.) to install BEFORE it can
#            do anything else. This is like installing dependencies before running code.
# WHAT IT DOES:
#   - required_version: Ensures you're using Terraform 1.0 or higher
#   - required_providers: Tells Terraform to download the Google Cloud provider plugin
#     from hashicorp/google registry, version 5.x
# ==============================================================================
terraform {
  required_version = ">= 1.0"

  required_providers {
    google = {
      source  = "hashicorp/google"  # Where to download the provider from
      version = "~> 5.0"             # Use version 5.x (not 4.x or 6.x)
    }
  }
}

# ==============================================================================
# STEP 2: PROVIDER CONFIGURATION BLOCK
# ==============================================================================
# PURPOSE: Configure authentication and default settings for Google Cloud API calls
# WHY SECOND: Now that Terraform knows to download the google provider (Step 1),
#             we configure HOW to use it. This sets up the API client.
# WHAT IT DOES:
#   - Tells Terraform which GCP project to create resources in (var.project_id)
#   - Sets default region for regional resources
#   - Automatically picks up credentials from GOOGLE_APPLICATION_CREDENTIALS env var
# DEPENDENCIES: Requires Step 1 to have declared google provider exists
# ==============================================================================
provider "google" {
  # Credentials will be picked up from GOOGLE_APPLICATION_CREDENTIALS environment variable
  # This is your service account JSON file path
  project = var.project_id  # From variables.tf
  region  = var.region      # Default region for resources
}

# ==============================================================================
# STEP 3A: CREATE GCS BUCKET (Data Lake Storage)
# ==============================================================================
# PURPOSE: Create a Google Cloud Storage bucket to store raw Parquet files
# WHAT IT DOES:
#   - Creates bucket named: de-zoomcamp-486808-week3-data-lake
#   - Stores data in US multi-region for high availability
#   - Enables versioning (keep old versions of files if overwritten)
#   - Auto-deletes files older than 30 days (cost optimization)
#   - force_destroy = true allows Terraform to delete bucket even if it has files
# DATA ENGINEERING: This is your "Data Lake" - stores raw Parquet files
# ==============================================================================
resource "google_storage_bucket" "data_lake" {
  name          = "${var.project_id}-week3-data-lake"  # Must be globally unique
  location      = var.location                         # US multi-region
  force_destroy = true  # Allow deletion even with files (for homework cleanup)

  storage_class = "STANDARD"  # Best for frequently accessed data
  uniform_bucket_level_access = true  # Modern IAM (not ACLs)

  # Keep old versions of files if overwritten (like git history for files)
  versioning {
    enabled = true
  }

  # Automatically delete files older than 30 days to save costs
  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age = 30  # Days
    }
  }
}

# ==============================================================================
# STEP 3B: CREATE BIGQUERY DATASET (Data Warehouse Schema)
# ==============================================================================
# PURPOSE: Create a BigQuery dataset (like a database schema) to hold tables
# WHY AFTER BUCKET: While this resource doesn't technically depend on the bucket,
#                   logically we create storage first, then the analytical layer.
#                   BigQuery will query data FROM GCS bucket created above.
# WHAT IT DOES:
#   - Creates dataset named: week3_taxi_data
#   - Sets location to match bucket (required for external tables)
#   - Auto-expires tables after 30 days (2592000000 ms = 30 days)
# SECURITY ANALOGY: Like creating a Splunk index to store normalized logs.
#                   The index (dataset) organizes where tables live.
# DATA ENGINEERING: Dataset = namespace for tables, like a schema in PostgreSQL
# ==============================================================================
resource "google_bigquery_dataset" "homework" {
  dataset_id  = var.bq_dataset_name  # week3_taxi_data
  location    = var.location         # Must match bucket location for external tables
  description = "Week 3 Homework: Yellow Taxi Data 2024"

  # Auto-delete tables older than 30 days (cost control for homework)
  default_table_expiration_ms = 2592000000  # 30 days in milliseconds
}

# ==============================================================================
# STEP 4: OUTPUTS
# ==============================================================================
# PURPOSE: Display important information after "terraform apply" completes
# WHY LAST: Outputs reference resources created above, so resources must be
#           declared first. Terraform evaluates outputs after all resources
#           are created successfully.
# WHAT IT DOES:
#   - Shows bucket name (needed for Python upload script)
#   - Shows bucket URL (for gsutil commands)
#   - Shows BigQuery dataset ID (for creating tables)
# SECURITY ANALOGY: Like printing API endpoint URLs after deploying a service:
#                   "Your GuardDuty findings are at https://..."
# USAGE: After "terraform apply", copy the gcs_bucket_name output and paste
#        it into the Python upload script (BUCKET_NAME variable)
# ==============================================================================
output "gcs_bucket_name" {
  value       = google_storage_bucket.data_lake.name
  description = "GCS bucket name for uploading Yellow Taxi parquet files"
}

output "gcs_bucket_url" {
  value       = "gs://${google_storage_bucket.data_lake.name}"
  description = "GCS bucket URL"
}

output "bigquery_dataset_id" {
  value       = google_bigquery_dataset.homework.dataset_id
  description = "BigQuery dataset ID"
}
