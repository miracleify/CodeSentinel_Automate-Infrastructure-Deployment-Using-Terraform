provider "aws" {
  region = var.aws_region
}

# Create VPC
resource "aws_vpc" "web_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "web-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "web_igw" {
  vpc_id = aws_vpc.web_vpc.id

  tags = {
    Name = "web-igw"
  }
}

# Public Subnet
resource "aws_subnet" "web_subnet" {
  vpc_id                  = aws_vpc.web_vpc.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  availability_zone       = var.availability_zone

  tags = {
    Name = "web-subnet"
  }
}

# Route Table
resource "aws_route_table" "web_route_table" {
  vpc_id = aws_vpc.web_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.web_igw.id
  }

  tags = {
    Name = "web-route-table"
  }
}

# Associate Subnet with Route Table
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.web_subnet.id
  route_table_id = aws_route_table.web_route_table.id
}

# Security Group
resource "aws_security_group" "web_sg" {
  vpc_id = aws_vpc.web_vpc.id

  # Allow SSH from anywhere
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTPS from anywhere
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "web-sg"
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.web_subnet.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  tags = {
    Name = "web-instance"
  }
}

# Elastic IP
resource "aws_eip" "web_eip" {
  domain   = "vpc" # updated (instead of deprecated vpc=true)
  instance = aws_instance.web.id

  tags = {
    Name = "web-eip"
  }
}

# Ansible Provisioning
resource "null_resource" "ansible_provisioner" {
  depends_on = [aws_instance.web, aws_eip.web_eip]

  provisioner "local-exec" {
    working_dir = path.module

    command = <<-EOC
      set -e
      echo "[web]" > ../ansible/hosts.ini
      echo "${aws_eip.web_eip.public_ip}" >> ../ansible/hosts.ini

      echo "⏳ Waiting for SSH to be ready..."
      for i in {1..12}; do
        if ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -i ${var.ssh_private_key_path} ubuntu@${aws_eip.web_eip.public_ip} 'echo ok' >/dev/null 2>&1; then
          echo "✅ SSH is ready!"
          break
        fi
        echo "Retrying in 10s..."
        sleep 10
      done

      ansible-playbook -i ../ansible/hosts.ini \
                 ../ansible/playbook.yml \
                 -u ubuntu \
                 --private-key ${var.ssh_private_key_path} \
                 -e "ansible_ssh_common_args='-o StrictHostKeyChecking=no'"
    EOC
  }
}
