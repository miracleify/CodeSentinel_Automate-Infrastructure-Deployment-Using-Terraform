# ------------------------------
# VPC and Networking Outputs
# ------------------------------
output "vpc_id" {
  description = "The ID of the VPC created"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet"
  value       = aws_subnet.public.id
}

output "internet_gateway_id" {
  description = "The ID of the Internet Gateway"
  value       = aws_internet_gateway.igw.id
}

output "route_table_id" {
  description = "The ID of the route table"
  value       = aws_route_table.public.id
}

# ------------------------------
# EC2 Instance Outputs
# ------------------------------
output "ec2_instance_id" {
  description = "ID of the EC2 instance created"
  value       = aws_instance.web.id
}

output "ec2_public_ip" {
  description = "Public IP of the EC2 instance (Elastic IP)"
  value       = aws_eip.web_eip.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.web.public_dns
}

# ------------------------------
# Security Group Outputs
# ------------------------------
output "security_group_id" {
  description = "The security group ID attached to the EC2"
  value       = aws_security_group.web_sg.id
}

# ------------------------------
# Elastic IP Outputs
# ------------------------------
output "elastic_ip_allocation_id" {
  description = "Allocation ID of the Elastic IP"
  value       = aws_eip.web_eip.id
}
