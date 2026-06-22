#!/bin/bash
# ML on AWS ParallelCluster - Setup & Cluster Creation
# Region: us-east-1
# ParallelCluster version: 3.14.2

set -e

# Step 1: Install ParallelCluster CLI
pip3 install -U "aws-parallelcluster==3.14.2"
pcluster version

# Step 2: Set region
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1

# Step 3: Deploy prerequisites (VPC, FSx Lustre, FSx OpenZFS, Security Group)
aws cloudformation create-stack \
  --stack-name parallelcluster-prerequisites \
  --template-url https://awsome-distributed-training.s3.amazonaws.com/templates/parallelcluster-prerequisites.yaml \
  --parameters ParameterKey=PrimarySubnetAZ,ParameterValue=us-east-1a \
  --capabilities CAPABILITY_IAM \
  --region ${AWS_REGION}

# Wait for completion (~5 minutes)
aws cloudformation wait stack-create-complete \
  --stack-name parallelcluster-prerequisites \
  --region ${AWS_REGION}
echo "Prerequisites stack deployed."

# Step 4: Fetch stack outputs
curl 'https://static.us-east-1.prod.workshops.aws/public/561e775d-8661-42a6-83f0-75aa4d0706c3/static/scripts/create_config.sh' --output create_config.sh
bash create_config.sh
source env_vars

# Step 5: Fix for IMDSv2 enforcement (if applicable)
sed -i 's/ImdsSupport: v1.0/ImdsSupport: v2.0/' config.yaml
sed -i 's/Secured: false/Secured: true/' config.yaml

# Step 6: Create cluster
pcluster create-cluster -n ml-cluster -c config.yaml

echo "Cluster creation initiated. Monitor with:"
echo "pcluster list-clusters --region ${AWS_REGION}"
