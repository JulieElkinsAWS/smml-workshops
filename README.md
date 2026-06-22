# SMML Deployment Workshops - Infrastructure as Code

CloudFormation templates and cluster configurations used to complete the Self-Managed Machine Learning (SMML) Ambassador deployment workshops for the Advanced Compute - HPC TFC.

## Workshop 1: SageMaker HyperPod (Slurm)

**Workshop URL:** https://awslabs.github.io/ai-on-sagemaker-hyperpod/docs/category/slurm

### Files
- `hyperpod-slurm/env_vars` — Environment variables for cluster creation
- `hyperpod-slurm/provisioning_parameters.json` — Lifecycle script configuration
- `hyperpod-slurm/create-cluster.sh` — CLI command to create the HyperPod cluster
- `hyperpod-slurm/train.sbatch` — Slurm batch script for Picotron distributed training

### Key Resources Created
| Resource | Value |
|----------|-------|
| Region | us-west-2 |
| CloudFormation Stack | `sagemaker-hyperpod` |
| Template | [main-stack-slurm-based-template.yaml](https://aws-sagemaker-hyperpod-cluster-setup-us-west-2-prod.s3.us-west-2.amazonaws.com/templates-slurm/main-stack-slurm-based-template.yaml) |
| S3 Bucket | `julie-hyperpod-bucket` |
| Controller | ml.m5.xlarge |
| Worker | ml.g5.12xlarge (4x A10G GPUs) |

### Troubleshooting Notes
- The `automate-cluster-creation.sh` script overwrites env_vars from CloudFormation outputs — bypass it and upload lifecycle scripts manually
- Install SSM Session Manager Plugin in Code Editor: `dpkg -x session-manager-plugin.deb ~/ssm-plugin`
- HyperPod SSM target format: `sagemaker-cluster:<cluster-id>_<group-name>-<instance-id>`
- Worker node has 3.5TB NVMe at `/opt/dlami/nvme` — use for Docker builds and enroot

---

## Workshop 2: ML on AWS ParallelCluster

**Workshop URL:** https://catalog.workshops.aws/ml-on-aws-parallelcluster/en-US

### Files
- `parallelcluster/config.yaml` — ParallelCluster configuration (IMDSv2 compatible)
- `parallelcluster/create-cluster.sh` — CLI commands to deploy prerequisites and cluster

### Key Resources Created
| Resource | Value |
|----------|-------|
| Region | us-east-1 |
| Prerequisites Stack | `parallelcluster-prerequisites` |
| Template | [parallelcluster-prerequisites.yaml](https://awsome-distributed-training.s3.amazonaws.com/templates/parallelcluster-prerequisites.yaml) |
| Cluster Name | `ml-cluster` |
| Head Node | m5.8xlarge |
| CPU Queue | m5.xlarge (0-4 auto-scaling) |
| GPU Queue | g5.12xlarge (0-2 auto-scaling) |
| Shared Storage | FSx Lustre + FSx OpenZFS |

### Troubleshooting Notes
- Account enforces IMDSv2: change `ImdsSupport: v1.0` → `v2.0` and `Secured: false` → `true`
- Set `AWS_REGION` and `AWS_DEFAULT_REGION` before running `create_config.sh`
- Connect to head node via SSM (no SSH key pair configured)
- Enroot/Pyxis fails on compute nodes — run preprocessing via Docker directly
- GPU nodes may hit InsufficientInstanceCapacity

---

## Cleanup

```bash
# Workshop 1 (HyperPod)
aws sagemaker delete-cluster --cluster-name julie-hyperpod-cluster --region us-west-2
aws cloudformation delete-stack --stack-name sagemaker-hyperpod --region us-west-2
aws s3 rm s3://julie-hyperpod-bucket --recursive --region us-west-2
aws s3 rb s3://julie-hyperpod-bucket --region us-west-2

# Workshop 2 (ParallelCluster)
pcluster delete-cluster -n ml-cluster --region us-east-1
aws cloudformation delete-stack --stack-name parallelcluster-prerequisites --region us-east-1
```
