variable "project_name" {
  description = "The name of the project to create"
  type        = string
  default     = "networking lab"
}

variable "environment" {
  description = "The environment to deploy the project in"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  default = "eu-east-1"
}

variable "my_ip" {
  description = "145.90.65.82/32"
  type        = string
}

variable "ssh_cidr" {
  description = "Allowed SSH IP range"
  type        = string
}

variable "key_name" {
  description = "AWS EC2 key pair"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

