terraform {
  backend "s3" {
    bucket = "REPLACE-WITH-YOUR-TFSTATE-BUCKET"
    key    = "nonprod-network/terraform.tfstate"
    region = "us-east-1"
  }
}
