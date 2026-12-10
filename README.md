# AWS Lift & Shift — Terraform Infrastructure

PHP **Laravel 12** application running on **PHP 8.3**, managed entirely by Terraform.  
Application deployment is handled separately via **Ansible** (your CI/CD repo).

---

## Architecture

```
Internet
   │
   ▼
[Nginx] ──── public subnet ──── [Jenkins]  [SonarQube]
   │                (10.0.1.0/24)
   │  FastCGI (port 9000)
   ▼
[App Server / PHP-FPM 8.3] ─── private subnet ─── [MySQL 8.0]
                (10.0.2.0/24)                       [Memcache]
   │
   └── S3 (artifact store, via IAM role)
```

| Server     | Subnet  | Ports open to internet        | PHP version |
|------------|---------|-------------------------------|-------------|
| Nginx      | public  | 80, 443 (all); 22 (your IP)   | —           |
| App        | private | 22, 80 (your IP); 9000 (Nginx)| PHP 8.3     |
| MySQL      | private | 22 (your IP); 3306 (App)      | —           |
| Memcache   | private | 22 (your IP); 11211 (App)     | —           |
| Jenkins    | public  | 22, 8080, 50000 (your IP)     | PHP 8.3 CLI |
| SonarQube  | public  | 22, 9000 (your IP + Jenkins)  | —           |

---

## Prerequisites

- Terraform ≥ 1.5
- AWS CLI configured (`aws configure` or IAM role on your machine)
- An existing EC2 key pair in the target region
- Your public IP (`curl -s ifconfig.me`)

---

## Quick Start

```bash
# 1. Clone and enter the repo
git clone <this-repo>
cd aws-terraform-lift-and-shift

# 2. Create your variables file
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — fill in my_ip, key_name, passwords, s3_bucket_name

# 3. Initialise Terraform
terraform init

# 4. Review what will be created
terraform plan

# 5. Apply
terraform apply
```

After apply, Terraform prints all IPs and an **Ansible inventory block** you can paste directly into your deployment repo.

---

## Important Notes

### Nginx ↔ App Server (FastCGI proxy)

Nginx forwards all `*.php` requests to PHP-FPM on the app server via **TCP port 9000**.  
The `SCRIPT_FILENAME` fastcgi param is set to `/var/www/html/public$fastcgi_script_name`, so your Ansible playbook must deploy the Laravel app to `/var/www/html` on the **app server**.

If you also want Nginx to serve compiled static assets (JS/CSS) locally, your Ansible playbook should copy the `public/` directory to Nginx as well, or point those assets to a CDN/S3.

### Laravel 12 `.env` values

After Ansible deploys the app, the `.env` on the app server should contain:

```env
DB_HOST=<mysql_private_ip>
DB_PORT=3306
DB_DATABASE=laraveldb
DB_USERNAME=laraveluser
DB_PASSWORD=<your_db_password>

CACHE_DRIVER=memcached
SESSION_DRIVER=memcached
MEMCACHED_HOST=<memcache_private_ip>
MEMCACHED_PORT=11211

AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=<s3_bucket_name>
```

### SonarQube first login

Default credentials: `admin / admin` — change immediately after first login.  
In Jenkins, add SonarQube server URL under **Manage Jenkins → Configure System → SonarQube servers**.

### Jenkins initial password

```bash
ssh -i ~/.ssh/<key>.pem ec2-user@<jenkins_public_ip>
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

### SSH to private servers (App / MySQL / Memcache)

These servers have no public IP. Use Nginx or Jenkins as a bastion:

```bash
ssh -J ec2-user@<nginx_public_ip> ec2-user@<app_private_ip>
```

---

## Destroying

```bash
terraform destroy
```

The S3 bucket has `force_destroy = false` to prevent accidental data loss.  
Empty it manually before destroying, or set `force_destroy = true` in `main.tf`.

---

## Extending

| Need | Where to change |
|---|---|
| Add HTTPS / SSL | Add ACM cert + listener in `instances.tf`, update Nginx config |
| RDS instead of EC2 MySQL | Replace `aws_instance.mysql` with `aws_db_instance` |
| ElastiCache instead of EC2 Memcache | Replace with `aws_elasticache_cluster` |
| Multi-AZ | Add a second `aws_subnet` per AZ, use an ALB in front of Nginx |
| Remote Terraform state | Add an S3 backend block in `main.tf` |
