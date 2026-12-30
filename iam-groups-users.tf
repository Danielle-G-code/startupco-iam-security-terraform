# Four IAM groups, 10 console only users, assign users to groups and 14 character password policy 
# Defines all human identities, group memeberships, console login profiles (with mandatory password reset) and account password rules
# Step 3 and 4a in console plus screenshot 2
# Also  links to variables.tf where the 10 users live


# password policy with upper, lower, one number, one non alphnum charac, 
# expire in 90days allow user to change own password and prevent reuse in last 5? 
# Also add the EnforceMFA? C:\Users\danie\projects\startupco-iam-security-terraform\policies-mfa.tf

#Password policy
resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_numbers                = true
  require_uppercase_characters   = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age                = 90
  password_reuse_prevention       = 5
  hard_expiry                     = false # this means users can change their password before it expires, but they will be forced to change it after 90 days
}

# 4 'doors'- 4 IAM groups for the 4 teams (Dev, Ops, Fin, Analyst)
resource "aws_iam_group" "teams" {
    for_each = var.team_members
    name     = each.key
}

# 10 IAM users showing their group (Dev, Ops, Fin, Analyst) 
locals { 
    user_group_pairs = merge([
        for group, users in var.team_members : {
            for user in users : user => {
                username = user
                group    = group
            }
        }
    ]...)
}

# creates the 10 IAM users and allocates them to their group (Dev, Ops, Fin and Analyst)
resource "aws_iam_user" "team_members" {
    for_each      = local.user_group_pairs
    name          = each.value.username
    force_destroy = true # saves time later by allowing a user to be deleted even if they have resources attached (e.g., access keys, MFA devices) as AWS blocks deleting user with MFA attached
}

# console login profile for each user, forces a password reset on first login
resource "aws_iam_user_login_profile" "console_access" {
    for_each                = local.user_group_pairs
    user                    = each.value.username
    password_reset_required = true # forces a password reset on first login
    depends_on = [aws_iam_user.team_members]
    lifecycle {
        ignore_changes = [password_reset_required] # prevents Terraform from trying to reset the password on every apply
    }
}

# group membership for each user, assigns them to their group (Dev, Ops, Fin and Analyst)
resource "aws_iam_user_group_membership" "group_membership" {
    for_each = local.user_group_pairs
    user = aws_iam_user.team_members[each.key].name
    groups = [aws_iam_group.teams[each.value.group].name]
}
