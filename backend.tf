terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}

# terraform {
#   backend "s3" {
#     bucket = "bucket-name"
#     key    = "dev/terraform.tfstate"
#     region = "region"
#   }
# }
