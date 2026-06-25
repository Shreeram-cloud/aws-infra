aws_region   = "ap-south-1"
project_name = "graviton-infra"
environment  = "dev"

# Network
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
enable_nat_gateway   = true

# Compute — Graviton t4g for dev (cost-optimised)
instance_type        = "t4g.small"
ami_id               = "ami-0f5ee92e2d63afc18"   # Amazon Linux 2023 ARM64 ap-south-1
asg_min_size         = 1
asg_max_size         = 2
asg_desired_capacity = 1
key_name             = ""

# Database — single-AZ for dev
db_name           = "appdb"
db_instance_class = "db.t4g.micro"
db_multi_az       = false

# Storage
s3_enable_versioning      = true
s3_lifecycle_glacier_days = 30
s3_lifecycle_expiry_days  = 90
