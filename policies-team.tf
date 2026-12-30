# Custom resource scoped policies (Dev and Analysts) alongside the managed policy attachments (Op and Fin)

# Developer scoped EC2 policy with read/write access to startupco-dev-assets 
resource "aws_iam_policy" "developer_ec2_least_privilege_policy" {
    name        = "developer-ec2-policy"
    description = "Developer least privilege policy with read/write access to startupco-dev-assets"
    policy      = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowEC2ReadOnlyView",
            "Effect": "Allow",
            "Action": [
                "ec2:Describe*",
                "ec2:GetSecurityGroupsForVpc"
            ],
            "Resource": "*"
        },
        {
            "Sid" : "AllowEC2ManagedDevInstancesOnly",
            "Effect" : "Allow",
            "Action" : [
                "ec2:RunInstances",
                "ec2:StartInstances",
                "ec2:StopInstances",
                "ec2:RebootInstances", 
                "ec2:TerminateInstances",
                "ec2:CreateTags",
            ]
            Resource    = "*" 
            Condition   = {
                StringEquals = {
                    "aws:ResourceTag/Environment" = "${var.dev_environment_tag}" # restricts the EC2 actions to only instances tagged with Environment=Dev
                }
            }
        }
    ]
})
}

# Developer scoped s3 policy with read/write access to startupco-dev-assets only 
resource "aws_iam_policy" "developer_s3_policy" {
    name        = "developer-s3-policy"
    description = "Developer S3 policy with read/write access to startupco-dev-assets"
    policy      = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid" : "AllowListDevAssetsBucket",
            "Effect" : "Allow"
            "Action": [
                "s3:ListBucket",
                "s3:GetBucketLocation",
            ],
            "Resource": "arn:aws:s3:::${var.startupco_dev_assets}" # restricts the S3 actions to only the startupco-dev-assets bucket in varaibles.tf
        },
        {
            "Sid" : "AllowReadWriteDevAssetsBucket",
            "Effect" : "Allow"
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ],
            "Resource": "arn:aws:s3:::${var.startupco_dev_assets}/*"
        }
    ]}
    )
}

# CloudWatch for developers
resource "aws_iam_group_policy_attachment" "developers_cloudwatch_logs" {
    group      = aws_iam_group.teams["Developer"].name
    policy_arn = "arn:aws:iam::aws:policy/CloudWatchReadOnlyAccess"
}

# Attach Dev S3 Read/Write policy 
resource "aws_iam_group_policy_attachment" "developers_s3_readwrite" {
    group      = aws_iam_group.teams["Developer"].name
    policy_arn = aws_iam_policy.developer_s3_policy.arn
}

# Attach Dev least privilege policy for EC2
resource "aws_iam_group_policy_attachment" "developers_ec2_least_privilege" {
    group      = aws_iam_group.teams["Developer"].name
    policy_arn = aws_iam_policy.developer_ec2_least_privilege_policy.arn
}

# Analyst -  Read only s3 and database access 
# s3 read only scoped to analyst data bucket 
resource "aws_iam_policy" "analyst_s3_policy" {
    name        = "analyst-s3-policy"
    description = "Analyst S3 policy with read-only access to startupco_analyst_data"
    policy      = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid" : "AllowListAnalystBucket",
            "Effect" : "Allow"
            "Action": [
                "s3:ListBucket",
                "s3:GetBucketLocation",
            ],
            "Resource": "arn:aws:s3:::${var.startupco_analyst_data}" # restricts the S3 actions to only the startupco_analyst_data bucket in varaibles.tf
        },
        {
            "Sid" : "AllowReadAnalystAssetsBucket",
            "Effect" : "Allow"
            "Action": [
                "s3:GetObject"
            ],
            "Resource": "arn:aws:s3:::${var.startupco_analyst_data}/*"
        }
    ]}
    )
}

# Attach S3 policy 
resource "aws_iam_group_policy_attachment" "analysts_s3_readonly" {
    group      = aws_iam_group.teams["Analyst"].name
    policy_arn = aws_iam_policy.analyst_s3_policy.arn
}

# Attach RDS read only managed policy to analysts group
resource "aws_iam_group_policy_attachment" "analysts_rds_readonly" {
    group      = aws_iam_group.teams["Analyst"].name
    policy_arn = "arn:aws:iam::aws:policy/AmazonRDSReadOnlyAccess"
}

# Operations - Full EC2, Cloudwatch access, systems manager access, rds management
# EC2 full access 
resource "aws_iam_group_policy_attachment" "operations_ec2_fullaccess" {
    group      = aws_iam_group.teams["Operations"].name
    policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
} 

# RDS - ops
resource "aws_iam_group_policy_attachment" "operations_rds_fullaccess" {
    group      = aws_iam_group.teams["Operations"].name
    policy_arn = "arn:aws:iam::aws:policy/AmazonRDSFullAccess"
}

# SSM - System mananger access - ops 
resource "aws_iam_group_policy_attachment" "operations_ssm_fullaccess" {
    group      = aws_iam_group.teams["Operations"].name
    policy_arn = "arn:aws:iam::aws:policy/AmazonSSMFullAccess"
}

# CloudWatch - ops 
resource "aws_iam_group_policy_attachment" "operations_cloudwatch_fullaccess" {
    group      = aws_iam_group.teams["Operations"].name
    policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

# Finance - cost explorer, aws budgets and read only resource access 
resource "aws_iam_group_policy_attachment" "finance_billing_readonly" {
    group      = aws_iam_group.teams["Finance"].name
    policy_arn = "arn:aws:iam::aws:policy/AWSBillingReadOnlyAccess"
}

# Attach Budgets Read-Only policy to Finance
resource "aws_iam_group_policy_attachment" "finance_budgets_readonly" {
  group      = aws_iam_group.teams["Finance"].name
  policy_arn = "arn:aws:iam::aws:policy/AWSBudgetsReadOnlyAccess"
}


# View only for resources and basic metadata across all AWS services
resource "aws_iam_group_policy_attachment" "finance_viewonly" {
    group      = aws_iam_group.teams["Finance"].name 
    policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}