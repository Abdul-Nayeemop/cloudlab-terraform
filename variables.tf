variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "cloudlab-tf"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "azs" {
  description = "Two Availability Zones"
  type        = list(string)
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the public subnets (one per AZ)"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs for the private subnets (one per AZ)"
  type        = list(string)
  default     = ["10.1.11.0/24", "10.1.12.0/24"]
}

variable "my_ip_cidr" {
  description = "My public IP for SSH, in CIDR form (x.x.x.x/32)"
  type        = string
}

variable "ami_id" {
  description = "AMI for web servers (cloudlab-web-ami-v2: app + Nginx + CloudWatch agent)"
  type        = string
  default     = "ami-0d6acef622ef6be43"
}

variable "instance_type" {
  description = "EC2 instance type for web servers"
  type        = string
  default     = "t3.micro"
}

variable "instance_profile_name" {
  description = "Existing IAM instance profile for web servers"
  type        = string
  default     = "cloudlab-ec2-role"
}