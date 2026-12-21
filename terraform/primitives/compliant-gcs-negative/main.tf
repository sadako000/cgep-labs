# terraform/primitives/compliant-gcs-negative/main.tf
provider "google" {
  project = "project-d8b39b3c-bc28-4ab8-91f"
  region  = "us-central1"
}

module "data_bucket" {
  source = "../../modules/compliant-gcs-bucket"

  gcp_project        = "project-d8b39b3c-bc28-4ab8-91f"
  project_label      = "cgep-lab"
  environment        = "prod"
  retention_days     = 30 # FAILS: prod requires >= 365
  bucket_name_suffix = "should-never-exist"
}

output "attestation" { value = module.data_bucket.compliance_attestation }
output "bucket_url" { value = module.data_bucket.bucket_url }
output "kms_key_id" { value = module.data_bucket.kms_key_id }