# aws-graviton-infra

Production-grade AWS infrastructure built with Terraform, optimised for cost using **Graviton (ARM64) instances**. Achieves ~35% better price-performance vs equivalent x86 instances.

Inspired by real-world cost optimisation work delivering significant infrastructure savings at enterprise scale.

---

## Architecture

```
                        ┌─────────────────────────────────────┐
                        │              VPC (10.0.0.0/16)      │
  Internet ──► ALB ──►  │  ┌──────────┐      ┌────────────┐  │
                        │  │ Public   │      │  Private   │  │
                        │  │ Subnets  │      │  Subnets   │  │
                        │  └──────────┘      └─────┬──────┘  │
                        │                          │          │
                        │                ┌─────────▼───────┐  │
                        │                │  ASG (Graviton) │  │
                        │                │  t4g / m7g      │  │
                        │                └─────────┬───────┘  │
                        │                          │          │
                        │                ┌─────────▼───────┐  │
                        │                │  RDS PostgreSQL │  │
                        │                │  db.t4g.*       │  │
                        │                └─────────────────┘  │
                        └─────────────────────────────────────┘
                                           │
                                    ┌──────▼──────┐
                                    │  S3 Bucket  │
                                    │  + Glacier  │
                                    └─────────────┘
```

## Graviton cost savings

| Resource | x86 equivalent | Graviton instance | Saving |
|----------|---------------|-------------------|--------|
| App server | t3.medium | t4g.medium | ~20% |
| Database | db.t3.medium | db.t4g.medium | ~20% |
| High-throughput | m5.large | m7g.large | ~35% |

Graviton3 (m7g, c7g) delivers up to **40% better price-performance** than comparable x86 instances for most workloads.

## Modules

| Module | What it provisions |
|--------|-------------------|
| `network` | VPC, public/private subnets, NAT gateway, route tables, VPC flow logs |
| `compute` | Launch template (ARM64), ASG with target tracking, ALB, IAM role, CloudWatch alarms |
| `database` | RDS PostgreSQL with encryption, multi-AZ option, enhanced monitoring, parameter group |
| `storage` | S3 with KMS encryption, versioning, Glacier lifecycle, access logging |

## CI/CD pipeline

```
PR opened          ──► Lint + Checkov security scan + terraform plan (posted as PR comment)
Merge to main      ──► terraform apply (dev) ──► plan (prod)
Manual approval    ──► terraform apply (prod)
```

Uses **GitHub OIDC** (no long-lived AWS access keys stored in GitHub secrets).

## Usage

### Prerequisites
- Terraform >= 1.5.0
- AWS CLI configured
- S3 bucket + DynamoDB table for remote state (names set in `main.tf` backend block)

### Deploy to dev

```bash
git clone https://github.com/shreerammk/aws-graviton-infra
cd aws-graviton-infra

terraform init

terraform plan \
  -var-file="environments/dev/terraform.tfvars" \
  -var="db_username=admin" \
  -var="db_password=<your-password>"

terraform apply \
  -var-file="environments/dev/terraform.tfvars" \
  -var="db_username=admin" \
  -var="db_password=<your-password>"
```

### Sensitive variables

Never commit `db_username` or `db_password`. Pass them via:
- CLI `-var` flags (as above)
- Environment variables: `export TF_VAR_db_password=...`
- GitHub Actions secrets (already wired in the workflow)

### GitHub Actions setup

1. Create an OIDC IAM role in AWS that trusts `token.actions.githubusercontent.com`
2. Add `AWS_ROLE_ARN` and `PROD_AWS_ROLE_ARN` as GitHub secrets
3. Create GitHub environments named `dev` and `prod` (add required reviewers to `prod`)
4. Add `DB_USERNAME`, `DB_PASSWORD`, `PROD_DB_USERNAME`, `PROD_DB_PASSWORD` as environment secrets

## Security highlights

- IMDSv2 enforced on all EC2 instances
- All EBS volumes encrypted
- RDS storage encrypted at rest
- S3 bucket public access fully blocked + KMS encryption
- Security groups: principle of least privilege (RDS only accepts traffic from app SG)
- VPC flow logs enabled
- No long-lived AWS credentials in CI (OIDC)

## Tech stack

- **IaC**: Terraform 1.7 with modular structure
- **Compute**: EC2 Graviton (ARM64) with Auto Scaling
- **Database**: RDS PostgreSQL 15 with enhanced monitoring
- **Storage**: S3 with Glacier lifecycle for cost optimisation
- **CI/CD**: GitHub Actions with OIDC auth, Checkov security scanning, TFLint
- **Observability**: CloudWatch alarms for CPU, RDS storage, ASG

---

Built by [Shreeram MK](https://www.linkedin.com/in/shreerammk) — DevOps Engineer | AWS Certified Security Specialist
