variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-north-1"
}

variable "aws_profile" {
  description = "Optional AWS CLI profile to use"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name (in the target region)"
  type        = string
}

variable "ssh_private_key_path" {
  description = "Local path to the private key that matches key_name"
  type        = string
}

variable "my_ip" {
  description = "Your public IP with /32 CIDR (e.g., 203.0.113.10/32) for SSH allow-list"
  type        = string
}

variable "name_prefix" {
  description = "Tag/name prefix"
  type        = string
  default     = "tf-ansible-demo"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}
