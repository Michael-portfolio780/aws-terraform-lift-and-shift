variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-north-1"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH access"
  type        = string
  default     = "sonar-key"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet (Nginx)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR for the private subnet (App, Memcache, MySQL)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "Availability zone for all resources"
  type        = string
  default     = "eu-north-1a"
}

# ---------------------------------------------------------------------------
# AMI — resolved dynamically via data.tf (Ubuntu 24.04 LTS)
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# Instance types
# ---------------------------------------------------------------------------
variable "nginx_instance_type" {
  description = "EC2 instance type for Nginx"
  type        = string
  default     = "t3.micro"
}

variable "app_instance_type" {
  description = "EC2 instance type for App server (PHP-FPM)"
  type        = string
  default     = "t3.small"
}

variable "memcache_instance_type" {
  description = "EC2 instance type for Memcache"
  type        = string
  default     = "t3.micro"
}

variable "mysql_instance_type" {
  description = "EC2 instance type for MySQL"
  type        = string
  default     = "t3.small"
}

# ---------------------------------------------------------------------------
# Database
# ---------------------------------------------------------------------------
variable "db_name" {
  description = "MySQL database name for the Laravel application"
  type        = string
  default     = "laraveldb"
}

variable "db_user" {
  description = "MySQL application user"
  type        = string
  default     = "laraveluser"
}

variable "db_password" {
  description = "MySQL application user password"
  type        = string
  sensitive   = true
  default     = "mydbpassuser"
}

variable "db_root_password" {
  description = "MySQL root password"
  type        = string
  sensitive   = true
  default     = "mydbpassroot"
}

# ---------------------------------------------------------------------------
# S3 / misc
# ---------------------------------------------------------------------------
variable "s3_bucket_name" {
  description = "Globally unique S3 bucket name to store application artifacts"
  type        = string
  default     = "aws-s3-bucket-lift-and-shift-120"
}

variable "project_name" {
  description = "Project name used as a tag prefix"
  type        = string
  default     = "lift-and-shift"
}

variable "environment" {
  description = "Environment tag (e.g. prod, staging)"
  type        = string
  default     = "production"
}
