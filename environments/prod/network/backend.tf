terraform {
  backend "s3" {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "prod-network/terraform.tfstate"
    region = "us-east-1"
  }
}
