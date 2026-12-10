# All instances use Ubuntu 24.04 LTS resolved from data.tf
locals {
  ubuntu_ami = data.aws_ssm_parameter.ubuntu_2404_ami.value
}

# ---------------------------------------------------------------------------
# Nginx — public subnet, entry point for all web traffic
# ---------------------------------------------------------------------------
resource "aws_instance" "nginx" {
  ami                         = local.ubuntu_ami
  instance_type               = var.nginx_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.nginx.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = templatefile("${path.module}/userdata/nginx.sh", {
    app_private_ip = aws_instance.app.private_ip
  })

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-nginx"
    Role = "web"
  }

  depends_on = [aws_instance.app]
}

# ---------------------------------------------------------------------------
# App Server — public subnet, PHP 8.3 / PHP-FPM / Laravel 12
# ---------------------------------------------------------------------------
resource "aws_instance" "app" {
  ami                         = local.ubuntu_ami
  instance_type               = var.app_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.app.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = file("${path.module}/userdata/app.sh")

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 30
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-app"
    Role = "app"
  }
}

# ---------------------------------------------------------------------------
# Memcache — public subnet
# ---------------------------------------------------------------------------
resource "aws_instance" "memcache" {
  ami                         = local.ubuntu_ami
  instance_type               = var.memcache_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.memcache.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = file("${path.module}/userdata/memcache.sh")

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-memcache"
    Role = "cache"
  }
}

# ---------------------------------------------------------------------------
# MySQL — public subnet
# ---------------------------------------------------------------------------
resource "aws_instance" "mysql" {
  ami                         = local.ubuntu_ami
  instance_type               = var.mysql_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.mysql.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = templatefile("${path.module}/userdata/mysql.sh", {
    db_root_password = var.db_root_password
    db_name          = var.db_name
    db_user          = var.db_user
    db_password      = var.db_password
  })

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 50
    delete_on_termination = true
    encrypted             = true
  }

  tags = {
    Name = "${var.project_name}-mysql"
    Role = "database"
  }
}
