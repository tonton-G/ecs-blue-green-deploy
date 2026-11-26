terraform {
  backend "s3" {
    bucket       = "ecs-blue-green-tfstate-82619221"
    key          = "prod/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}