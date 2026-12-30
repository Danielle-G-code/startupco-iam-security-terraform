# StartupCo AWS IAM Security & Governance Baseline: Automated least-privilege RBAC and MFA enforcement with Terraform

> **Part 2 of 2 (Infrastructure as Code & Least-Privilege Hardening):** Builds on my [v1 AWS Console & SSO Root Lockdown baseline](https://github.com/Danielle-G-code/startupco-iam-security-console-solution/) by codifying the IAM architecture in Terraform and replacing broad AWS-managed policies with tag-scoped and bucket-scoped custom policies.

![IAM Architecture Diagram](docs/00-StartupCo-Starting-Architecture.png)

## The problem

StartupCo, a fast-growing tech startup behind a newly launched fitness tracking application, had all 10 employees sharing the AWS root account credentials via team chat with no MFA, no password policy, and no separation of duties across their development and production environments (EC2, S3, RDS, and CloudWatch). Because a single compromised credential or accidental deletion could expose sensitive user fitness data or take down production infrastructure, their CTO needed an urgent security baseline enforcing least-privilege access without slowing down daily engineering work.

## What I built

I recreated and hardened the initial [v1 AWS Console baseline](https://github.com/Danielle-G-code/startupco-iam-security-console-solution/) as a repeatable **Terraform Infrastructure-as-Code (`v2`)** deployment. The configuration locks down account access behind a 14-character password policy and mandatory Force-MFA (`EnforcedMFAPolicy`), provisions 4 role-based IAM groups (`Developer`, `Analyst`, `Operations`, `Finance`) and 10 console-only users with zero static access keys, and enforces strict least-privilege boundaries across StartupCo's EC2, S3, RDS, CloudWatch, Systems Manager, and Billing services.

## Decisions I made

- **Chose custom tag-scoped and bucket-scoped JSON policies over AWS-managed wildcard policies** (`AmazonEC2FullAccess` and `AmazonS3FullAccess`) for Developers and Analysts because managed policies grant access across all environments, whereas restricting Developers to EC2 instances tagged `Environment = Dev` and `startupco-dev-assets`—and Analysts solely to read-only access on `startupco-analytics-data` and RDS—protects production user data.
- **Chose Terraform Infrastructure-as-Code over manual AWS Console configuration (`v1`)** because defining all groups, custom policies, and resource tags (`ManagedBy = Terraform`) in version-controlled `.tf` files eliminates configuration drift, provides a clear Git audit trail for security reviews, and enables rapid, zero-cost teardown (`terraform destroy`).
- **Chose console-only sign-in with forced first-login password rotation (`password_reset_required = true`) over static IAM access keys** so zero long-lived programmatic credentials exist that could be shared in chat or leaked on developer laptops.

## What broke and how I fixed it

- **Eventual-consistency race condition (`NoSuchEntity: The user with name Analyst-McGonagall cannot be found`):** During `terraform apply`, Terraform created IAM users and immediately attempted to attach their console login profiles milliseconds later before AWS IAM had propagated the user globally. I resolved this by referencing `each.value.name` and adding an explicit `depends_on = [aws_iam_user.employees]` block on `aws_iam_user_login_profile` so profile creation waits until user provisioning completes.
- **Non-attachable and path-prefixed AWS-managed policy ARNs (`NoSuchEntity`):** Attaching `AWSCostAndUsageReportAutomationPolicy` and `arn:aws:iam::aws:policy/ViewOnlyAccess` failed because the first is a service-linked policy and the second lives under AWS's `job-function/` namespace. I replaced the automation policy with `AWSBudgetsReadOnlyAccess` and updated the ARN to `arn:aws:iam::aws:policy/job-function/ViewOnlyAccess`.

## Result

- **100% automated deployment and teardown** of 4 IAM groups, 10 users, 4 custom least-privilege policies, and account-wide MFA enforcement in under **30 seconds** (`terraform apply` / `terraform destroy`), replacing ~30 minutes of error-prone manual Console setup.
- **Eliminated root account sharing** across all 10 StartupCo employees (`4 Developers`, `2 Operations`, `1 Finance Manager`, `3 Data Analysts`) while maintaining **£0.00 ongoing infrastructure cost**.
- **Verified live security controls:** Unauthenticated MFA sessions are blocked with `AccessDenied` before MFA registration, first-login password rotation is enforced, and zero static access keys exist across any user.

## How to run it

```bash
git clone https://github.com[you]/startupco-iam-security-terraform.git
cd startupco-iam-security-terraform
terraform init
terraform plan
terraform apply
```

To retrieve the dynamic Console sign-in URL and initial one-time passwords for testing:

```bash
terraform output iam_console_signin_url
terraform output -json initial_console_passwords
```

To tear down all test resources cleanly when finished:

```bash
terraform destroy
```

---

## Verification Evidence

### 1. Terraform Apply & Outputs
![Terraform Apply Outputs](docs/01-terraform-apply-outputs.png)

### 2. Provisioned IAM Users (Console-Only, Zero Access Keys)
![IAM Users No Access Keys](docs/02-iam-users-no-access-keys.png)

### 3. Developer Group — Custom Tag & Bucket-Scoped Policies
![Developer Custom Scoped Policies](docs/03-developer-custom-scoped-policies.png)

### 4. Analyst Group — Custom Bucket-Scoped Read-Only Policy
![Analyst Custom Scoped Policy](docs/04-analyst-custom-scoped-policy.png)

### 5. First-Login Mandatory Password Rotation (`Dev-Harry`)
![First Login Password Reset](docs/05-password-reset-first-login.png)

### 6. Live Force-MFA Guardrail Verification (`AccessDenied` Without MFA)
![Live MFA Enforcement Test](docs/06-live-mfa-and-least-privilege-test.png)

---

**Previous Phase (`v1`):** [AWS Console & SSO Baseline](https://github.com/Danielle-G-code/startupco-iam-security-console-solution/)



