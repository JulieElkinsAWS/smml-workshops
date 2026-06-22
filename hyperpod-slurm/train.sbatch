#!/bin/bash
#SBATCH --nodes=1
#SBATCH --job-name=picotron
#SBATCH --output=logs/%x_%j.out
#SBATCH --exclusive
#SBATCH --partition=dev

set -ex;

GPUS_PER_NODE=2
WORKDIR=/opt/dlami/nvme/awsome-distributed-ai/3.test_cases/pytorch/picotron/SmolLM-1.7B/slurm

export FI_EFA_USE_HUGE_PAGE=0
export FI_PROVIDER=efa
export NCCL_SOCKET_IFNAME=^docker,lo,veth

declare -a SRUN_ARGS=(
    --container-image  ${WORKDIR}/picotron.sqsh
    --container-mounts "${WORKDIR}"
    --container-workdir ${WORKDIR}
)

declare -a TORCHRUN_ARGS=(
    --nproc_per_node=$GPUS_PER_NODE
    --nnodes=$SLURM_JOB_NUM_NODES
    --rdzv_id=$SLURM_JOB_ID
    --rdzv_backend=c10d
    --rdzv_endpoint=$(hostname)
)

AUTO_RESUME=""
if [ -d "/opt/sagemaker_cluster" ]; then
    echo "Detected Hyperpod cluster.. enabling --auto-resume=1"
    AUTO_RESUME="--auto-resume=1"
fi

mkdir -p ${WORKDIR}/logs

srun ${AUTO_RESUME} -l "${SRUN_ARGS[@]}" torchrun "${TORCHRUN_ARGS[@]}" \
    /picotron/train.py --config ${WORKDIR}/conf/llama-1B-tp2/config.json
