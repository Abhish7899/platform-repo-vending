terraform {
  required_version = "~> 1.17.0"
  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
  backend "s3" {
    bucket       = "tf-platform-state-297681905096-ap-southeast-2"
    key          = "prod/repo-vending/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "github" {
  owner          = "Abhish7899"
  write_delay_ms = 5000
}
