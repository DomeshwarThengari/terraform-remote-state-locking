terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }


  backend "s3" {
    bucket = "my-test-bucket-for-remote-infra"
    key    = "terraform.tfstate"
    region = "us-east-1"
    use_lockfile = true
    dynamodb_table = "remote-infra-table"
  }
}

