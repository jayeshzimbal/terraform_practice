terraform {
  backend "s3" {
    bucket = "jayesh-666911022653-ap-south-1-an"
    key    = "terraform/terraform.tfstate"
    region = "ap-south-1"
  }
}
