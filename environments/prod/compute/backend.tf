terraform {
  backend "s3" {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "prod-compute/terraform.tfstate"
    region = "us-east-1"
  }
}
