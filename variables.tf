# Team user lists and scoped S3 bucket NAMES  
# Stores reusable inputs (team memeber lists and bucket names in one place so you dont repeat strings across the code)
# Step 2 on the console and proof 2 screenshot - where list the 10 individually and then add the scoped s3 bucket names (arns)
# No need to actually crreate the buckets themselves jsut the names eg startupco-dev-assets (variables.tf)
# example arn arn:aws:s3:::startupco-dev-assets (policies-team.tf) - create policy before bucket exists 
# linked to iam-groups-users.tf 
# when run terraform apply you will see the 10 users and 4 groups created


# Varaibles 
## AWS region varaible for Terraform configuration
variable "aws_region" {
    description = "The AWS region for StartupCo IAM deployment" 
    type        = string
    default     = "eu-west-2" # Terraform will connect to AWS in the eu-west-2 region
}

## AWS profile varaible for Terraform configuration
variable "aws_profile" {
    description = "The AWS profile to use for SSO authentication in StartupCo IAM deployment" 
    type        = string
    default     = "sky-admin" # Terraform will use the sky-admin SSO profile for authentication
}

## AWS default tags varaible for Terraform configuration
variable "aws_default_tags" {
    description = "Default tags to apply to StartupCo IAM deployment" 
    type        = map(string)
    default     = {
        Project     = "startupco-iam-security"
        ManagedBy   = "Terraform"
        Environment = "Security-Baseline"
    }
}

# 10 IAM users varaible for Terraform configuration
variable "team_members" {
    description = "List of console-only team members assinged to their groups for StartupCo IAM deployment"
    type        = map(list(string))
    default     = {
        Developer   = ["Dev-Harry", "Dev-Hermione", "Dev-Ron", "Dev-Neville"]
        Operations  = ["Ops-Dobby", "Ops-Hagrid"]
        Finance     = ["Fin-Draco"]
        Analyst     = ["Analyst-Dumbledore", "Analyst-McGonagall", "Analyst-Snape"]
    }
}

# Scoped S3 bucket names varaible for Terraform configuration
## Developers 
variable "startupco_dev_assets" {
    description = "Scoped s3 bucket name for Developers, read and write access"
    type        = string
    default     = "startupco-dev-assets" # Scoped s3 bucket name for Developers, read and write access
}

## Analysts 
variable "startupco_analyst_data" {
    description = "Scoped s3 bucket name for Analysts, read only access"
    type        = string
    default     = "startupco-analyst-data" # Scoped s3 bucket name for Analysts, read only access
}

# Dev Environment Tag for EC2 in policies-team.tf
variable "dev_environment_tag" {
    description = "Tag for Dev environment to restrict EC2 actions to only instances tagged with Environment=Dev"
    type = string
    default = "dev" 
}