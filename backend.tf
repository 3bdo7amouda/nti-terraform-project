terraform {
  backend "s3" {
    bucket = "nti-demo-terraform-remote-state"
    key    = "terraform"
    region = "ap-south-1"
  }
}