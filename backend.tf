terraform {
    backend "s3"{
        bucket = "bucket_name"
        key = eks/terraform.tfstate
        region =ap-south-1
        dynamodb_table = "terraform-lock" 
        encryption = true

    }
}