aws_region   = "ap-south-1"
project_name = "graviton-infra"
environment  = "prod"

# Network
vpc_cidr             = "10.1.0.0/16"
availability_zones   = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.10.0/24", "10.1.11.0/24"]
enable_nat_gateway   = true

# Compute — Graviton m7g for prod (more headroom)
instance_type        = "m7g.large"
ami_id               = "ami-0f5ee92e2d63afc18"   # Amazon Linux 2023 ARM64 ap-south-1
asg_min_size         = 2
asg_max_size         = 8
asg_desired_capacity = 3
key_name             = ""

# Database — Multi-AZ for prod HA
db_name           = "appdb"
db_instance_class = "db.t4g.medium"
db_multi_az       = true

# Storage
s3_enable_versioning      = true
s3_lifecycle_glacier_days = 90
s3_lifecycle_expiry_days  = 365
