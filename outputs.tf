# ---------------------------------------------------------------------------
# Nginx — primary entry point
# ---------------------------------------------------------------------------
output "nginx_public_ip" {
  description = "Public IP of Nginx — point your DNS A record here"
  value       = aws_instance.nginx.public_ip
}

output "nginx_public_dns" {
  description = "Public DNS of Nginx"
  value       = aws_instance.nginx.public_dns
}

output "app_url" {
  description = "Application URL"
  value       = "http://${aws_instance.nginx.public_ip}"
}

# ---------------------------------------------------------------------------
# All instance public IPs (for SSH)
# ---------------------------------------------------------------------------
output "app_public_ip" {
  description = "Public IP of the PHP-FPM app server"
  value       = aws_instance.app.public_ip
}

output "app_private_ip" {
  description = "Private IP of the PHP-FPM app server (used by Nginx upstream)"
  value       = aws_instance.app.private_ip
}

output "mysql_public_ip" {
  description = "Public IP of the MySQL server"
  value       = aws_instance.mysql.public_ip
}

output "mysql_private_ip" {
  description = "Private IP of the MySQL server (used by App server)"
  value       = aws_instance.mysql.private_ip
}

output "memcache_public_ip" {
  description = "Public IP of the Memcache server"
  value       = aws_instance.memcache.public_ip
}

output "memcache_private_ip" {
  description = "Private IP of the Memcache server (used by App server)"
  value       = aws_instance.memcache.private_ip
}

# ---------------------------------------------------------------------------
# S3
# ---------------------------------------------------------------------------
output "s3_bucket_name" {
  description = "S3 bucket storing application artifacts"
  value       = aws_s3_bucket.app_artifacts.bucket
}

output "s3_bucket_arn" {
  description = "ARN of the S3 artifact bucket"
  value       = aws_s3_bucket.app_artifacts.arn
}

# ---------------------------------------------------------------------------
# Ansible inventory
# ---------------------------------------------------------------------------
output "ansible_inventory_hint" {
  description = "Paste into your Ansible inventory"
  value       = <<-INV
    [nginx]
    ${aws_instance.nginx.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/sonar-key.pem

    [app]
    ${aws_instance.app.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/sonar-key.pem

    [mysql]
    ${aws_instance.mysql.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/sonar-key.pem

    [memcache]
    ${aws_instance.memcache.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/sonar-key.pem
  INV
}
