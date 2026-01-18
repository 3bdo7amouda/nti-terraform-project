# AWS Infrastructure with Terraform

## 📋 Project Overview

This Terraform project deploys a production-ready AWS infrastructure with VPC, subnets, security groups, and EC2 instances configured with Nginx web servers. The infrastructure supports multiple environments (production and non-production) with environment-specific security configurations.

**Author:** DevOps Engineer with 30+ years of experience  
**Last Updated:** January 18, 2026  
**Terraform Version:** >= 1.0.0  
**AWS Provider:** >= 5.0  

---

## 🏗️ Architecture Diagram

```
┌────────────────────────────────────────────────────────────────┐
│                      AWS VPC (10.0.0.0/24)                     │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              Internet Gateway (IGW)                       │  │
│  └───────────────────────┬──────────────────────────────────┘  │
│                          │                                      │
│  ┌───────────────────────┴──────────────────────────────────┐  │
│  │         Public Route Table (0.0.0.0/0 → IGW)             │  │
│  └───────────────────────┬──────────────────────────────────┘  │
│                          │                                      │
│  ┌───────────────────────┴──────────────────────────────────┐  │
│  │        Public Subnet (10.0.0.0/25)                       │  │
│  │  ┌────────────────────────────────────────────────────┐  │  │
│  │  │   EC2 Instance (t3.micro)                          │  │  │
│  │  │   • Public IP: Auto-assigned                       │  │  │
│  │  │   • Nginx Web Server                               │  │  │
│  │  │   • Security Group: HTTP/SSH                       │  │  │
│  │  │   • SSH Key: terraform-deployer-key                │  │  │
│  │  └────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │       Private Subnet (10.0.0.128/25)                     │  │
│  │  ┌────────────────────────────────────────────────────┐  │  │
│  │  │   EC2 Instance (Optional - if count >= 2)          │  │  │
│  │  │   • No Public IP                                   │  │  │
│  │  │   • Internal communications only                   │  │  │
│  │  └────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
terraform/
├── README.md                    # This file
├── main.tf                      # Root module - orchestrates child modules
├── variables.tf                 # Root variable definitions
├── outputs.tf                   # Root outputs (aggregates module outputs)
├── providers.tf                 # AWS provider configuration
├── backend.tf                   # S3 backend for remote state
├── locals_non_prod.json        # Non-production environment config
├── locals_prod.json            # Production environment config
├── terraform-instances.log     # Local-exec provisioner output
├── .gitignore                  # Git ignore patterns
│
└── modules/
    ├── VPC/
    │   ├── main.tf             # VPC, Subnets, IGW, Routes, Security Groups
    │   ├── variables.tf        # VPC module inputs
    │   └── outputs.tf          # VPC module outputs
    │
    └── ec2/
        ├── main.tf             # EC2 instances, Key Pair, Provisioners
        ├── variables.tf        # EC2 module inputs
        └── outputs.tf          # EC2 module outputs
```

---

## 🎯 Features

### Infrastructure Components

✅ **VPC Module**
- Custom VPC with configurable CIDR block
- Public and private subnets
- Internet Gateway for public internet access
- Custom route tables with proper associations
- Dynamic security groups with environment-aware rules
- Lifecycle policies (`prevent_destroy` on critical resources)

✅ **EC2 Module**
- SSH key pair management
- Auto-configured EC2 instances with Nginx
- Conditional instance creation based on count
- Remote-exec provisioners for automated setup
- Local-exec provisioners for logging
- Lifecycle policies (`create_before_destroy` for zero-downtime)

### Key Features

- **Multi-Environment Support**: Separate configurations for prod/non-prod
- **Modular Design**: Reusable VPC and EC2 modules
- **Dynamic Security Groups**: Rules driven by JSON configuration
- **Automated Provisioning**: Nginx installation and configuration via provisioners
- **Infrastructure as Code**: Complete infrastructure defined in code
- **State Management**: Remote state storage in S3 with DynamoDB locking
- **JSON-Driven Configuration**: Easy environment switching via JSON files

---

## 📦 Prerequisites

### Required Software

```bash
# Terraform
terraform >= 1.0.0

# AWS CLI
aws-cli >= 2.0.0

# SSH Client
OpenSSH >= 7.0

# jq (for JSON manipulation)
jq >= 1.6
```

### Installation (Ubuntu/Debian)

```bash
# Update package list
sudo apt-get update

# Install required packages
sudo apt-get install -y wget unzip curl jq

# Install Terraform
wget https://releases.hashicorp.com/terraform/1.6.6/terraform_1.6.6_linux_amd64.zip
unzip terraform_1.6.6_linux_amd64.zip
sudo mv terraform /usr/local/bin/
terraform version

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

### AWS Requirements

- **AWS Account** with administrative access
- **IAM Permissions** required:
  ```json
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "ec2:*",
          "vpc:*",
          "s3:*",
          "dynamodb:*"
        ],
        "Resource": "*"
      }
    ]
  }
  ```

---

## 🚀 Quick Start Guide

### Step 1: Generate SSH Key Pair

```bash
# Generate RSA key pair (4096-bit for security)
ssh-keygen -t rsa -b 4096 -f ~/.ssh/terraform-key -N ""

# Set correct permissions
chmod 600 ~/.ssh/terraform-key
chmod 644 ~/.ssh/terraform-key.pub

# Verify keys created
ls -la ~/.ssh/terraform-key*
```

### Step 2: Configure AWS Credentials

```bash
# Configure AWS CLI
aws configure
# AWS Access Key ID: YOUR_ACCESS_KEY
# AWS Secret Access Key: YOUR_SECRET_KEY
# Default region: us-east-2
# Default output format: json

# Verify credentials
aws sts get-caller-identity
```

### Step 3: Initialize Terraform

```bash
# Navigate to project directory
cd ~/terraform

# Initialize Terraform
terraform init

# Expected output:
# Initializing modules...
# Initializing the backend...
# Initializing provider plugins...
# Terraform has been successfully initialized!
```

### Step 4: Plan Infrastructure

```bash
# Review what will be created
terraform plan -var-file="locals_non_prod.json"

# Save plan to file for audit
terraform plan -var-file="locals_non_prod.json" -out=tfplan
terraform show -json tfplan | jq > plan-review.json
```

### Step 5: Deploy Infrastructure

```bash
# Apply configuration
terraform apply -var-file="locals_non_prod.json"

# Type 'yes' when prompted
# Wait for completion (approximately 2-3 minutes)
```

### Step 6: Verify Deployment

```bash
# Check outputs
terraform output

# Test web server
curl http://$(terraform output -raw public_instance_ip)
# Expected: <h1>Hello from Terraform</h1>

# Test SSH access
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip)
```

---

## ⚙️ Configuration Guide

### Environment Variables (JSON)

#### Non-Production Configuration (`locals_non_prod.json`)

```json
{
    "vpc_1_cider": "10.0.0.0/24",
    "pub_sub_cider": "10.0.0.0/25",
    "pri_sub_cider": "10.0.0.128/25",
    "environment": "non-prod",
    "instance_type": "t3.micro",
    "instance_count": 1,
    "ingress_rules": [
      {
        "from_port": 80,
        "to_port": 80,
        "protocol": "tcp",
        "cidr_blocks": ["0.0.0.0/0"],
        "description": "HTTP"
      },
      {
        "from_port": 22,
        "to_port": 22,
        "protocol": "tcp",
        "cidr_blocks": ["0.0.0.0/0"],
        "description": "SSH"
      }
    ]
}
```

#### Production Configuration (`locals_prod.json`)

```json
{
    "vpc_1_cider": "10.1.0.0/24",
    "pub_sub_cider": "10.1.0.0/25",
    "pri_sub_cider": "10.1.0.128/25",
    "environment": "prod",
    "instance_type": "t3.small",
    "instance_count": 2,
    "ingress_rules": [
      {
        "from_port": 443,
        "to_port": 443,
        "protocol": "tcp",
        "cidr_blocks": ["0.0.0.0/0"],
        "description": "HTTPS"
      },
      {
        "from_port": 22,
        "to_port": 22,
        "protocol": "tcp",
        "cidr_blocks": ["10.0.0.0/8"],
        "description": "SSH from internal only"
      }
    ]
}
```

### Configuration Parameters Explained

| Parameter | Description | Example | Notes |
|-----------|-------------|---------|-------|
| `vpc_1_cider` | VPC CIDR block | 10.0.0.0/24 | 256 IP addresses |
| `pub_sub_cider` | Public subnet CIDR | 10.0.0.0/25 | 128 IPs (first half) |
| `pri_sub_cider` | Private subnet CIDR | 10.0.0.128/25 | 128 IPs (second half) |
| `environment` | Environment name | prod / non-prod | Affects naming and tagging |
| `instance_type` | EC2 instance size | t3.micro, t3.small | Choose based on workload |
| `instance_count` | Number of instances | 1 or 2 | 1=public only, 2=public+private |
| `ingress_rules` | Security group rules | Array of objects | Dynamic firewall rules |

### CIDR Block Planning

```
VPC:            10.0.0.0/24     (256 IPs: 10.0.0.0 - 10.0.0.255)
  ├─ Public:    10.0.0.0/25     (128 IPs: 10.0.0.0 - 10.0.0.127)
  └─ Private:   10.0.0.128/25   (128 IPs: 10.0.0.128 - 10.0.0.255)
```

**AWS Reserved IPs per Subnet:**
- `.0` - Network address
- `.1` - VPC router
- `.2` - DNS server
- `.3` - Future use
- `.255` - Broadcast (not used in VPC but reserved)

**Usable IPs:** 251 total (123 per subnet)

---

## �� Security Best Practices

### 1. SSH Key Management

```bash
# NEVER commit private keys to git
echo "*.pem" >> .gitignore
echo "terraform-key" >> .gitignore
echo "terraform-key.pub" >> .gitignore

# Store keys securely
chmod 600 ~/.ssh/terraform-key
chown $USER:$USER ~/.ssh/terraform-key

# Use SSH agent for key management
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/terraform-key
```

### 2. Security Group Rules

**Non-Production:**
- SSH: 0.0.0.0/0 (open for development)
- HTTP: 0.0.0.0/0 (public web access)

**Production:**
- SSH: Restricted to corporate IP range or VPN
- HTTPS: 0.0.0.0/0 (secure public access)
- HTTP: Redirect to HTTPS (not directly allowed)

### 3. State File Security

```hcl
# backend.tf
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "terraform/state"
    region         = "us-east-2"
    encrypt        = true                    # Encrypt state at rest
    dynamodb_table = "terraform-state-lock"  # Enable state locking
    acl            = "private"               # Private ACL
  }
}
```

**State File Contains Sensitive Data:**
- Private IPs
- Resource IDs
- Configuration details
- Never commit `terraform.tfstate` to git

### 4. IAM Best Practices

```bash
# Use IAM roles instead of access keys when possible
# Create least-privilege IAM policies
# Enable MFA for AWS accounts
# Rotate access keys regularly
# Use AWS Secrets Manager for sensitive data
```

---

## 🔧 Operations Guide

### Daily Operations

#### Check Infrastructure Status

```bash
# List all resources
terraform state list

# Show specific resource
terraform state show module.ec2.aws_instance.pub_ec2[0]

# Refresh state from AWS
terraform refresh -var-file="locals_non_prod.json"

# Validate configuration
terraform validate
```

#### Update Infrastructure

```bash
# Modify JSON configuration
nano locals_non_prod.json

# Plan changes
terraform plan -var-file="locals_non_prod.json"

# Apply changes
terraform apply -var-file="locals_non_prod.json"
```

#### Access EC2 Instances

```bash
# SSH to public instance
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip)

# Check Nginx status
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip) \
  "sudo systemctl status nginx"

# View Nginx logs
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip) \
  "sudo journalctl -u nginx -n 50"
```

### Scaling Operations

#### Horizontal Scaling (Add/Remove Instances)

```bash
# Scale to 2 instances (adds private instance)
jq '.instance_count = 2' locals_non_prod.json > tmp.json && mv tmp.json locals_non_prod.json
terraform apply -var-file="locals_non_prod.json"

# Scale down to 1 instance
jq '.instance_count = 1' locals_non_prod.json > tmp.json && mv tmp.json locals_non_prod.json
terraform apply -var-file="locals_non_prod.json"
```

#### Vertical Scaling (Change Instance Type)

```bash
# Upgrade to t3.small
jq '.instance_type = "t3.small"' locals_non_prod.json > tmp.json && mv tmp.json locals_non_prod.json
terraform apply -var-file="locals_non_prod.json"

# Note: Instance will be replaced due to create_before_destroy lifecycle
```

### Environment Management

#### Switch to Production

```bash
# Deploy production environment
terraform workspace new prod  # Optional: use workspaces
terraform plan -var-file="locals_prod.json"
terraform apply -var-file="locals_prod.json"
```

#### Maintain Multiple Environments

```bash
# Use Terraform workspaces
terraform workspace list
terraform workspace new staging
terraform workspace select prod

# Or use separate state files
terraform apply -var-file="locals_prod.json" -state="prod.tfstate"
```

---

## 🛠️ Troubleshooting

### Common Issues and Solutions

#### Issue 1: SSH Connection Timeout

**Symptoms:**
```bash
ssh: connect to host x.x.x.x port 22: Connection timed out
```

**Solutions:**
```bash
# 1. Check security group allows SSH from your IP
aws ec2 describe-security-groups --group-ids $(terraform output -raw security_group_id)

# 2. Verify instance is running
aws ec2 describe-instances --instance-ids $(terraform output -raw public_instance_id)

# 3. Check public IP is assigned
terraform output public_instance_ip

# 4. Wait for instance to fully boot (cloud-init)
# Wait 2-3 minutes after creation
```

#### Issue 2: Web Server Not Responding

**Symptoms:**
```bash
curl: (7) Failed to connect to x.x.x.x port 80
```

**Solutions:**
```bash
# 1. SSH into instance and check Nginx
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip)
sudo systemctl status nginx

# 2. Check if provisioner completed
cat /var/www/html/index.html

# 3. Check firewall
sudo ufw status

# 4. Restart Nginx
sudo systemctl restart nginx
```

#### Issue 3: Terraform State Lock

**Symptoms:**
```
Error: Error acquiring the state lock
```

**Solutions:**
```bash
# 1. Wait for other operations to complete

# 2. Force unlock (use with caution)
terraform force-unlock LOCK_ID

# 3. Check DynamoDB table for stuck locks
aws dynamodb scan --table-name terraform-state-lock
```

#### Issue 4: AWS Credentials Error

**Symptoms:**
```
Error: No valid credential sources found
```

**Solutions:**
```bash
# 1. Verify AWS credentials
aws sts get-caller-identity

# 2. Reconfigure AWS CLI
aws configure

# 3. Check environment variables
echo $AWS_ACCESS_KEY_ID
echo $AWS_SECRET_ACCESS_KEY

# 4. Use named profile
export AWS_PROFILE=default
terraform apply -var-file="locals_non_prod.json"
```

#### Issue 5: Provisioner Fails

**Symptoms:**
```
Error: remote-exec provisioner error
```

**Solutions:**
```bash
# 1. Check SSH key permissions
chmod 600 ~/.ssh/terraform-key

# 2. Wait longer for cloud-init
# Increase timeout in connection block to 10m

# 3. Test SSH manually
ssh -i ~/.ssh/terraform-key ubuntu@<public_ip>

# 4. Check provisioner logs
# Terraform shows output during apply

# 5. Taint resource to force recreation
terraform taint module.ec2.aws_instance.pub_ec2[0]
terraform apply -var-file="locals_non_prod.json"
```

---

## 📊 Monitoring and Logging

### CloudWatch Integration

```bash
# View EC2 metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=$(terraform output -raw public_instance_id) \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average
```

### Application Logs

```bash
# Nginx access logs
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip) \
  "sudo tail -f /var/log/nginx/access.log"

# Nginx error logs
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip) \
  "sudo tail -f /var/log/nginx/error.log"

# System logs
ssh -i ~/.ssh/terraform-key ubuntu@$(terraform output -raw public_instance_ip) \
  "sudo journalctl -xe"
```

### Terraform Logs

```bash
# Enable debug logging
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform-debug.log

# Run terraform with logging
terraform apply -var-file="locals_non_prod.json"

# Disable logging
unset TF_LOG
unset TF_LOG_PATH
```

---

## 🔄 Backup and Disaster Recovery

### State Backup

```bash
# Manual state backup
terraform state pull > terraform.tfstate.backup.$(date +%Y%m%d-%H%M%S)

# Restore from backup
terraform state push terraform.tfstate.backup.20260118-120000
```

### EC2 Instance Backup

```bash
# Create AMI from running instance
aws ec2 create-image \
  --instance-id $(terraform output -raw public_instance_id) \
  --name "backup-$(date +%Y%m%d-%H%M%S)" \
  --description "Terraform instance backup"

# List AMIs
aws ec2 describe-images --owners self
```

### Disaster Recovery Plan

1. **State File Recovery**
   - State stored in S3 with versioning enabled
   - DynamoDB table for state locking
   - Regular backups to separate S3 bucket

2. **Infrastructure Recreation**
   ```bash
   # Destroy compromised infrastructure
   terraform destroy -var-file="locals_non_prod.json"
   
   # Recreate from scratch
   terraform apply -var-file="locals_non_prod.json"
   ```

3. **Data Recovery**
   - EC2 AMI snapshots (daily)
   - Configuration stored in version control
   - Automated backup scripts

---

## 🧪 Testing

### Infrastructure Testing

```bash
# Validate Terraform syntax
terraform validate

# Format code
terraform fmt -recursive

# Plan without applying
terraform plan -var-file="locals_non_prod.json"

# Dry-run destroy
terraform plan -destroy -var-file="locals_non_prod.json"
```

### Web Server Testing

```bash
# HTTP response test
curl -I http://$(terraform output -raw public_instance_ip)
# Expected: HTTP/1.1 200 OK

# Content test
curl http://$(terraform output -raw public_instance_ip) | grep "Hello from Terraform"

# Load test (using Apache Bench)
ab -n 1000 -c 10 http://$(terraform output -raw public_instance_ip)/
```

### Security Testing

```bash
# Port scan
nmap -p 22,80,443 $(terraform output -raw public_instance_ip)

# SSL/TLS test (if HTTPS configured)
openssl s_client -connect $(terraform output -raw public_instance_ip):443

# Security group audit
aws ec2 describe-security-groups \
  --group-ids $(terraform output -raw security_group_id) \
  --query 'SecurityGroups[0].IpPermissions'
```

---

## 🗑️ Cleanup

### Destroy Infrastructure

```bash
# Plan destroy
terraform plan -destroy -var-file="locals_non_prod.json"

# Destroy all resources
terraform destroy -var-file="locals_non_prod.json"

# Type 'yes' to confirm

# Verify all resources deleted
terraform state list
# Should return empty
```

### Complete Cleanup

```bash
# Remove Terraform files
rm -rf .terraform/
rm -f .terraform.lock.hcl
rm -f terraform.tfstate*
rm -f tfplan
rm -f terraform-instances.log

# Remove SSH keys (if no longer needed)
rm -f ~/.ssh/terraform-key*

# Clear AWS CLI cache
rm -rf ~/.aws/cli/cache/
```

### Partial Cleanup

```bash
# Destroy only EC2 instances
terraform destroy -target=module.ec2 -var-file="locals_non_prod.json"

# Destroy specific resource
terraform destroy -target=module.ec2.aws_instance.pub_ec2[0] -var-file="locals_non_prod.json"
```

---

## 📚 Additional Resources

### Official Documentation
- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

### Useful Commands Reference

```bash
# Terraform Commands
terraform init          # Initialize working directory
terraform validate      # Validate configuration
terraform plan          # Show execution plan
terraform apply         # Apply changes
terraform destroy       # Destroy infrastructure
terraform output        # Show outputs
terraform state         # State management
terraform fmt           # Format code
terraform graph         # Generate dependency graph

# AWS CLI Commands
aws ec2 describe-instances
aws ec2 describe-vpcs
aws ec2 describe-subnets
aws ec2 describe-security-groups
aws s3 ls
aws sts get-caller-identity
```

---

## 🤝 Contributing

### Code Standards

- Use consistent formatting (`terraform fmt`)
- Add comments for complex logic
- Update documentation for changes
- Test before committing
- Use meaningful commit messages

### Git Workflow

```bash
# Create feature branch
git checkout -b feature/new-module

# Make changes
# ...

# Format and validate
terraform fmt -recursive
terraform validate

# Commit changes
git add .
git commit -m "feat: add new EC2 module functionality"

# Push to remote
git push origin feature/new-module

# Create pull request
```

---

## 📝 Changelog

### Version 1.0.0 (2026-01-18)
- Initial release
- VPC module with public/private subnets
- EC2 module with automated Nginx setup
- Dynamic security groups
- JSON-based configuration
- Remote state with S3 backend
- Lifecycle policies
- Comprehensive documentation

---

## 📄 License

This project is licensed under the MIT License.

---

## 👤 Author

**Senior DevOps Engineer**
- Experience: 30+ years in infrastructure automation
- Specialization: Terraform, AWS, CI/CD, Infrastructure as Code
- Contact: [Your contact information]

---

## ⚠️ Important Notes

1. **Never commit sensitive data** (keys, passwords, state files)
2. **Always use remote state** in production environments
3. **Enable state locking** to prevent concurrent modifications
4. **Test in non-prod** before applying to production
5. **Review plans carefully** before applying
6. **Keep Terraform versions** consistent across team
7. **Document all changes** for audit trails
8. **Backup state files** regularly
9. **Use version control** for all Terraform code
10. **Follow security best practices** for AWS resources

---

## 🎓 Learning Resources

- [HashiCorp Learn - Terraform](https://learn.hashicorp.com/terraform)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [Terraform AWS Examples](https://github.com/terraform-aws-modules)
- [Infrastructure as Code Patterns](https://www.terraform.io/docs/language/modules/develop/patterns.html)

---

**Last Updated:** January 18, 2026  
**Document Version:** 1.0.0  
**Maintained by:** DevOps Team
