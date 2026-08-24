terraform {
  backend "s3" {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "peering/terraform.tfstate"
    region = "us-east-1"
  }
}
