#!/bin/bash
# run_unav_mapper_docker.sh
# Professional launcher script for UNav Mapper Docker job
# - Automatically mounts data and optional config file
# - Supports NVIDIA GPU
# - Optional: rebuild the image if needed

set -e

IMAGE_NAME="unav-mapper"
CONTAINER_NAME="unav-mapper-job"
WORKSPACE="/workspace"

# Optional: Build the Docker image (uncomment the following line if you want to always build before running)
# docker build -t ${IMAGE_NAME} .

# Check if an external mapping_config.py exists and set up the mount accordingly
CONFIG_FILE_HOST="$(pwd)/mapping_config.py"
CONFIG_FILE_CONTAINER="${WORKSPACE}/mapping_config.py"
CONFIG_MOUNT=""
if [ -f "$CONFIG_FILE_HOST" ]; then
  echo "🔄 Using external config: $CONFIG_FILE_HOST"
  CONFIG_MOUNT="-v $CONFIG_FILE_HOST:$CONFIG_FILE_CONTAINER"
else
  echo "⚠️  External config file not found, using default config inside image."
fi

# Run the Docker container
docker run --gpus all --rm -it \
  --name ${CONTAINER_NAME} \
  -v /mnt/data/UNav-IO:/mnt/data/UNav-IO \
  ${CONFIG_MOUNT} \
  ${IMAGE_NAME}
