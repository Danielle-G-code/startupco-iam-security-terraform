# Verification: checked IAM sign-in URL and confirmed all 10 users/4 groups were created
# Console sign in URL and created group/user summaries 
# Prints your account sign in URL and created user/group summary in your terminal after terraform apply finishes

# Get AWS account ID - no hardcoding account ID into GitHub
data "aws_caller_identity" "current" {}

# Build IAM Sign-In Link - glues ID into standard IAM login URL clickable in CLI
output "iam_console_signin_url" {
    description = "AWS IAM Console Sign-In URL for startupco"
    value       = "https://${data.aws_caller_identity.current.account_id}.signin.aws.amazon.com/console"
}

# Print the 4 Group ARNs - loops through 
output "group_arns" {
    description = "ARNs of the created IAM groups for startupco"
    value       = {for k, v in aws_iam_group.teams : k => v.arn}
}

# Print the 4 custom policy ARNs 
output "custom_policy_arns" {
    description = "ARNs of the created custom MFA and IAM policies for startupco"
    value       = {
        enforce_mfa   = aws_iam_policy.enforced_mfa_policy.arn
        developer_ec2 = aws_iam_policy.developer_ec2_least_privilege_policy.arn
        developer_s3  = aws_iam_policy.developer_s3_policy.arn
        analyst_s3    = aws_iam_policy.analyst_s3_policy.arn
    }
}

# Get inital passwords safely - loops through to get random one time password, sensitive = true hides them during terraform apply
output "initial_console_passwords" {
    description = "Initial passwords for the created IAM users (used first sign in and then forced reset)"
    value       = {for k, v in aws_iam_user_login_profile.console_access : k => v.password}
    sensitive   = true
}
