# Terraform and AWS providers (using the sky-admin SSO profile in eu-west-2)
# Tells Terraform to connect to AWS in eu-west-2 using sky-admin SSO credentials (therefore no hardcoded keys)
# No.1 on console and screenshot 1 - root account lockdown and credential audit?

# Defines Terraform configuration and required providers
terraform { 
  required_providers { 
    aws = {
      source  = "hashicorp/aws" # The AWS provider is sourced from HashiCorp's official registry
      version = "~> 6.0" # Using the latest v6.x.x release of the AWS provider
    }
  }
}

# Configures AWS provider with the specified region and profile, including default tags for all resources created by this Terraform configuration
# varaibles stored in variables.tf file and referenced here to avoid hardcoding values in the provider block
provider "aws" {
  region = var.aws_region # Terraform will connect to AWS in the eu-west-2 region
  profile = var.aws_profile # Terraform will use the sky-admin SSO profile for authentication

  # Default Tags
  default_tags {
    tags = var.aws_default_tags # Terraform will apply the default tags to all resources created by this configuration in varaibles.tf
    }
}




