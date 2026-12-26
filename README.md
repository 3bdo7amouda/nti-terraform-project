# AWS Infrastructure with Terraform

> AWS infrastructure deployment with VPC, EC2, and automated Nginx web server configuration.

[![Terraform](https://img.shields.io/badge/Terraform-≥1.0.0-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-ap--south--1-FF9900?logo=amazon-aws)](https://aws.amazon.com/)

---

## 📋 Overview

This project automates the deployment of AWS infrastructure using Terraform with modular architecture, supporting multiple environments (production and non-production) with dynamic configuration.

**Key Features:**
- Modular VPC and EC2 infrastructure
- Multi-environment support (prod/non-prod)
- Dynamic security group rules
- Automated Nginx web server setup
- S3 remote state
- Lifecycle policies for resource protection

---

## 🏗️ Architecture

```
┌────────────────────────────────────────┐
│         AWS VPC (10.0.0.0/24)          │
│                                        │
│  Internet Gateway                      │
│         ↓                              │
│  ┌──────────────┐  ┌──────────────┐  │
│  │ Public Subnet│  │Private Subnet│  │
│  │ 10.0.0.0/25  │  │10.0.0.128/25 │  │
│  │              │  │              │  │
│  │ EC2 + Nginx  │  │ EC2 (opt)    │  │
│  └──────────────┘  └──────────────┘  │
│                                        │
│  Security Group: HTTP/HTTPS/SSH        │
└────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
nti-terraform-project/
├── main.tf                   # Root module
├── variables.tf              # Input variables
├── outputs.tf                # Output values
├── providers.tf              # AWS provider config
├── backend.tf                # S3 backend setup
├── locals_non_prod.json     # Non-prod configuration
├── locals_prod.json         # Production configuration
└── modules/
    ├── VPC/                 # Network infrastructure
    └── ec2/                 # Compute resources
```

---

## 🚀 Quick Start

### Prerequisites

```bash
terraform >= 1.0.0
aws-cli >= 2.0.0
```

### Setup

```bash
# 1. Generate SSH key
ssh-keygen -t rsa -b 4096 -f ~/.ssh/terraform-key -N ""

# 2. Configure AWS credentials
aws configure

# 3. Initialize Terraform
terraform init

# 4. Deploy infrastructure
terraform apply -var-file="locals_non_prod.json"

# 5. Access web server
curl http://$(terraform output -raw public_instance_ip)
```

---

## ⚙️ Configuration

### Environment Variables

**Non-Production** (`locals_non_prod.json`):
```json
{
  "vpc_1_cider": "10.0.0.0/24",
  "environment": "non-prod",
  "instance_type": "t3.micro",
  "instance_count": 1,
  "ingress_rules": [...]
}
```

**Production** (`locals_prod.json`):
```json
{
  "environment": "prod",
  "instance_type": "t3.micro",
  "instance_count": 1,
  "ingress_rules": [...]
}
```

### Key Parameters

| Parameter | Non-Prod | Production |
|-----------|----------|------------|
| Instance Type | t3.micro | t3.micro |
| Instances | 1 public, 1 private | 1 public, 1 private |
| Port 80 (HTTP) | Open | Closed |
| Port 443 (HTTPS) | Closed | Open |
| SSH Access | 0.0.0.0/0 (lab only) | 10.0.0.0/8 (private networks) |

Production SSH needs a VPN, a bastion or another private route into the VPC. Nginx serves plain HTTP by default, so production needs a TLS certificate before port 443 answers.

---

## 🔒 Lifecycle Policies

### VPC Protection
```hcl
lifecycle {
  prevent_destroy = true  # Prevents accidental VPC deletion
}
```

### EC2 Zero-Downtime Updates
```hcl
lifecycle {
  create_before_destroy = true  # Creates new instance before destroying old
}
```

---

## 🛠️ Common Commands

```bash
# Plan changes
terraform plan -var-file="locals_non_prod.json"

# Apply changes
terraform apply -var-file="locals_non_prod.json"

# Show outputs
terraform output

# SSH to instance
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip)

# Destroy infrastructure
terraform destroy -var-file="locals_non_prod.json"
```

---

## 📊 Infrastructure Components

### VPC Module
- Custom VPC with configurable CIDR
- Public and private subnets
- Internet Gateway
- Route tables with associations
- Dynamic security groups

### EC2 Module
- SSH key pair management
- Auto-configured EC2 instances
- Nginx installed on first boot with user data
- Conditional instance creation

---

## 🔐 Security

**Protected by `.gitignore`:**
- SSH private keys
- Terraform state files
- AWS credentials
- Log files

**Backend Security:**
- State is kept in an S3 bucket, not in Git

---

## 📝 Outputs

After deployment, access:

```bash
terraform output
```

**Available outputs:**
- `public_instance_ip` - Public IP address
- `vpc_id` - VPC identifier
- `security_group_id` - Security group ID
- `public_subnet_id` - Public subnet ID
- `private_subnet_id` - Private subnet ID

---

## 🧹 Cleanup

```bash
# Destroy all resources
terraform destroy -var-file="locals_non_prod.json"

# Remove local files
rm -rf .terraform/ terraform.tfstate*
```

---

## 📚 Documentation

- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

MIT

---

## 👤 Author

**Abdelrahman Hamouda**

- GitHub: [@3bdo7amouda](https://github.com/3bdo7amouda)
- Email: abdelrahman.hamouda29@gmail.com

---

## ⭐ Acknowledgments

- HashiCorp Terraform team
- AWS documentation
- Open source community

---

**Version:** 1.0.0  
**Last Updated:** January 18, 2026  
**Status:** Training project from the NTI DevOps internship
