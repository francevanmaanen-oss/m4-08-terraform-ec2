# Lab M4.08 – Deploy EC2 Infrastructure with Terraform

## Overview

This lab demonstrates how to deploy AWS EC2 infrastructure using Terraform.

The infrastructure includes:

- Web and application EC2 instances
- Security groups configured as code
- Latest Amazon Linux 2 AMI using Terraform data sources
- User data scripts for automatic Apache installation
- Multi-instance deployment using `count`
- CloudWatch detailed monitoring
- EBS root volume configuration
- Instance tagging

---

# Technologies Used

- Terraform
- AWS EC2
- AWS Security Groups
- Amazon Linux 2
- CloudWatch
- Bash scripting

---

# Infrastructure Created

## Security Groups

### Web Security Group
- HTTP (80) open to the internet
- HTTPS (443) open to the internet
- SSH (22) restricted to my IP

### App Security Group
- Port 8080 allowed only from web servers
- SSH allowed from web security group

---

# EC2 Instances

## Web Tier
- 2 EC2 instances
- Apache installed automatically using user data
- Publicly accessible

## App Tier
- 2 EC2 instances
- Internal application servers

---

# Features Implemented

- Terraform variables
- Terraform outputs
- AMI data sources
- EC2 user data
- CloudWatch monitoring
- Encrypted EBS volumes
- Instance metadata protection
- Resource tagging
- Multi-instance deployment using `count`

---

# Project Structure

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── security-groups.tf
├── install-web.sh
├── terraform.tfvars
├── .gitignore
├── README.md
└── screenshots/
```

---

# Commands Used

## Initialize Terraform

```bash
terraform init
```

## Validate Configuration

```bash
terraform validate
```

## Preview Changes

```bash
terraform plan
```

## Deploy Infrastructure

```bash
terraform apply
```

## Destroy Infrastructure

```bash
terraform destroy
```

---

# Screenshots

Screenshots included in the `screenshots/` folder:

- EC2 instances
- Terraform outputs
- CloudWatch monitoring

---

# Learning Outcomes

Through this lab I learned how to:

- Deploy infrastructure as code using Terraform
- Configure AWS security groups
- Use Terraform data sources
- Automate EC2 setup using user data
- Manage multiple EC2 instances efficiently
- Configure monitoring and storage settings
- Troubleshoot Terraform and AWS networking issues

---

# Author

France van Maanen