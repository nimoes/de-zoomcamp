# Week 3: Data Warehouse Homework

## Infrastructure Setup with Terraform

### Step 1: Initialize Terraform

```bash
cd ~/GitHub/de-zoomcamp/week3-data-warehouse/terraform

# Extract project ID from your credentials
PROJECT_ID=$(cat /home/seo/de-zoomcamp-486808-c90131acaa5d.json | grep project_id | cut -d'"' -f4)
echo "Project ID: $PROJECT_ID"

# Initialize Terraform
terraform init

# Preview what will be created
terraform plan -var="project_id=$PROJECT_ID"

# Create the resources
terraform apply -var="project_id=$PROJECT_ID"
```

### Step 2: Verify Resources Created

```bash
# Check outputs
terraform output

# Should show:
# - gcs_bucket_name
# - gcs_bucket_url  
# - bigquery_dataset_id
```

### Step 3: Load Data to GCS

```bash
# Get bucket name
BUCKET=$(cd terraform && terraform output -raw gcs_bucket_name)

# Option A: Download and upload files manually
for month in 01 02 03 04 05 06; do
  curl -O https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2024-${month}.parquet
done

gsutil -m cp yellow_tripdata_2024-*.parquet gs://$BUCKET/

# Option B: Use Python script (if available)
# python scripts/load_yellow_taxi_data.py
```

### Step 4: Continue with SQL Queries

See `sql/homework_queries.sql` for Question 1 onwards.

## Homework Progress

- [ ] Infrastructure created (Terraform)
- [ ] Data uploaded to GCS (6 parquet files)
- [ ] Question 1: Count records
- [ ] Question 2: Data read estimation
- [ ] Question 3: Columnar storage
- [ ] Question 4: Zero fare trips
- [ ] Question 5: Partitioning
- [ ] Question 6: Partition benefits
- [ ] Question 7: External table storage
- [ ] Question 8: Clustering
- [ ] Question 9: Table scans

## Clean Up

```bash
cd terraform
terraform destroy -var="project_id=$PROJECT_ID"
```
