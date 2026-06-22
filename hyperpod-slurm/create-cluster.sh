#!/bin/bash
# SageMaker HyperPod Cluster Creation
# Region: us-west-2
# Prerequisites: CloudFormation stack deployed, lifecycle scripts uploaded to S3

set -e

# Source environment variables
source env_vars

# Upload lifecycle scripts to S3
echo "Uploading lifecycle scripts..."
aws s3 cp --recursive /path/to/base-config/ s3://${BUCKET}/src --region ${AWS_REGION}

# Upload provisioning parameters
aws s3 cp provisioning_parameters.json s3://${BUCKET}/src/ --region ${AWS_REGION}

# Create the cluster
echo "Creating HyperPod cluster..."
aws sagemaker create-cluster \
  --cluster-name julie-hyperpod-cluster \
  --instance-groups '[
    {
      "InstanceGroupName": "controller-machine",
      "InstanceType": "ml.m5.xlarge",
      "InstanceCount": 1,
      "LifeCycleConfig": {
        "SourceS3Uri": "s3://'"${BUCKET}"'/src",
        "OnCreate": "on_create.sh"
      },
      "ExecutionRole": "'"${ROLE}"'"
    },
    {
      "InstanceGroupName": "worker-group-1",
      "InstanceType": "ml.g5.12xlarge",
      "InstanceCount": 1,
      "LifeCycleConfig": {
        "SourceS3Uri": "s3://'"${BUCKET}"'/src",
        "OnCreate": "on_create.sh"
      },
      "ExecutionRole": "'"${ROLE}"'"
    }
  ]' \
  --vpc-config '{
    "SecurityGroupIds": ["'"${SECURITY_GROUP}"'"],
    "Subnets": ["'"${SUBNET_ID}"'"]
  }' \
  --region ${AWS_REGION}

echo "Cluster creation initiated. Monitor with:"
echo "aws sagemaker describe-cluster --cluster-name julie-hyperpod-cluster --region ${AWS_REGION} --query 'ClusterStatus'"
