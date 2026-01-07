# AWS Resource Monitoring Shell Script

## 📌 Overview
This project is a **Bash-based AWS Resource Monitoring script** that inventories key AWS resources and generates a timestamped report using the **AWS CLI**.

The script is designed to work with:
- ✅ **IAM Roles (recommended for EC2)**
- ✅ **AWS CLI profiles**
- ✅ Multiple AWS services via command-line options

It follows **DevOps best practices** such as strict error handling, modular functions, and pre-flight authentication checks.

---

## 🛠️ Features
- Modular, function-based Bash script
- Supports IAM Role or AWS profile authentication
- Command-line options for region, profile, and services
- Generates timestamped audit reports
- Clean, readable output
- Production-safe (`set -euo pipefail`)

---

## 📂 AWS Services Covered
- S3 Buckets  
- EC2 Instances  
- Lambda Functions  
- IAM Users  
- RDS Instances  
- EBS Volumes  
- VPCs  

---

## 📋 Prerequisites
- Linux / Ubuntu
- Bash (v4+)
- AWS CLI v2 installed
- Either:
  - IAM Role attached to EC2 **(recommended)**  
  - OR AWS CLI configured using `aws configure`

Verify AWS CLI:
```bash
aws --version

