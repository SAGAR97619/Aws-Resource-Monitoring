#!/bin/bash

# -------------------------------------------------
# STEP 1: Enable strict mode for safe execution
# -------------------------------------------------
set -euo pipefail


# -------------------------------------------------
# STEP 2: Default configuration
# PROFILE is optional (IAM Role preferred on EC2)
# -------------------------------------------------
PROFILE=""
REGION="ap-south-1"
SERVICES="all"
TIMESTAMP=$(date +%F_%H-%M)
REPORT="AWS_Resource_Report_${TIMESTAMP}.txt"


# -------------------------------------------------
# STEP 3: Usage / help function
# -------------------------------------------------
usage() {
  echo "Usage: $0 [-p profile] [-r region] [-s services]"
  echo "Services: s3, ec2, lambda, iam, rds, ebs, vpc, all"
  exit 1
}


# -------------------------------------------------
# STEP 4: Parse command-line arguments
# -------------------------------------------------
while getopts ":p:r:s:h" opt; do
  case $opt in
    p) PROFILE="$OPTARG" ;;
    r) REGION="$OPTARG" ;;
    s) SERVICES="$OPTARG" ;;
    h) usage ;;
    *) usage ;;
  esac
done


# -------------------------------------------------
# STEP 5: Export AWS settings
# Profile is exported ONLY if explicitly provided
# -------------------------------------------------
export AWS_DEFAULT_REGION="$REGION"

if [[ -n "$PROFILE" ]]; then
  export AWS_PROFILE="$PROFILE"
fi


# -------------------------------------------------
# STEP 6: Pre-flight AWS authentication check
# Verifies IAM Role or profile works
# -------------------------------------------------
if ! aws sts get-caller-identity >/dev/null 2>&1; then
  echo "ERROR: AWS authentication failed."
  echo "Attach an IAM Role or configure AWS CLI."
  exit 1
fi


# -------------------------------------------------
# STEP 7: Helper function for section headers
# -------------------------------------------------
header() {
  echo -e "\n-------------------------------" >> "$REPORT"
  echo "### $1" >> "$REPORT"
}


# -------------------------------------------------
# STEP 8: Start report with metadata
# -------------------------------------------------
echo "===== AWS Resource Report =====" > "$REPORT"
echo "Region  : $REGION" >> "$REPORT"
[[ -n "$PROFILE" ]] && echo "Profile : $PROFILE" >> "$REPORT"
date >> "$REPORT"


# -------------------------------------------------
# STEP 9: AWS service inventory functions
# -------------------------------------------------

s3_report() {
  header "S3 Buckets"
  aws s3 ls >> "$REPORT"
}

ec2_report() {
  header "EC2 Instances"
  aws ec2 describe-instances \
    --query 'Reservations[].Instances[].InstanceId' \
    --output table >> "$REPORT"
}

lambda_report() {
  header "Lambda Functions"
  aws lambda list-functions \
    --query 'Functions[].FunctionName' \
    --output table >> "$REPORT"
}

iam_report() {
  header "IAM Users"
  aws iam list-users \
    --query 'Users[].UserName' \
    --output table >> "$REPORT"
}

rds_report() {
  header "RDS Instances"
  aws rds describe-db-instances \
    --query 'DBInstances[].DBInstanceIdentifier' \
    --output table >> "$REPORT"
}

ebs_report() {
  header "EBS Volumes"
  aws ec2 describe-volumes \
    --query 'Volumes[].VolumeId' \
    --output table >> "$REPORT"
}

vpc_report() {
  header "VPCs"
  aws ec2 describe-vpcs \
    --query 'Vpcs[].VpcId' \
    --output table >> "$REPORT"
}


# -------------------------------------------------
# STEP 10: Execute based on selected services
# -------------------------------------------------
case "$SERVICES" in
  s3) s3_report ;;
  ec2) ec2_report ;;
  lambda) lambda_report ;;
  iam) iam_report ;;
  rds) rds_report ;;
  ebs) ebs_report ;;
  vpc) vpc_report ;;
  all)
    s3_report
    ec2_report
    lambda_report
    iam_report
    rds_report
    ebs_report
    vpc_report
    ;;
  *) usage ;;
esac


# -------------------------------------------------
# STEP 11: Finalize report
# -------------------------------------------------
echo -e "\n===== Report Completed =====" >> "$REPORT"
echo "Report generated successfully: $REPORT"
