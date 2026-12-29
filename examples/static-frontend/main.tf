terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}

module "static_site" {
  source = "../../modules/static-site"

  name_prefix = "demo-spa"
  sites = {
    web = {
      default_root_object      = "index.html"
      error_response_page_path = "/index.html"
      price_class              = "PriceClass_100"
      force_destroy            = true
    }
  }
}

output "cloudfront_domains" {
  description = "CloudFront distribution domain names."
  value       = module.static_site.distribution_domain_names
}
