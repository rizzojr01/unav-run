#!/bin/bash
# unav_batch_mapping.sh
# Professional shell pipeline for UNav mapping: SLAM + feature + triangulation
# Runs all steps in sequence. Each docker runs once and then exits.

set -e

# ----- 1. 参数定义 -----
DATA_ROOT="/mnt/data/UNav-IO"
FEATURE_MODEL="DinoV2Salad"
PLACE="New_York_City"
BUILDING="LightHouse"
FLOOR="6_floor"

DATA_TEMP_ROOT="$DATA_ROOT/temp"
DATA_FINAL_ROOT="$DATA_ROOT/data"

# SLAM输入视频、YAML、输出路径参数按你的实际情况补全
VOCAB_PATH="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/orb_vocab.dbow2"
CONFIG_YAML="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/equirectangular.yaml"
VIDEO_PATH="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/input.mp4"
EVAL_LOG_DIR="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/eval"
MAP_DB_OUT="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/map.db"
PC_OUT="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/pc_out.ply"
KF_OUT="$DATA_TEMP_ROOT/$PLACE/$BUILDING/$FLOOR/keyframes"

# ----- 2. Step 1: 运行SLAM -----
echo "=== [1/3] Running dense SLAM (stella_vslam_dense) ... ==="
docker run --gpus all --rm \
    -v $DATA_ROOT:/data \
    stella_vslam_dense \
    bash -c "
      cd /stella_vslam_examples/build && \
      ./run_video_slam \
        -v \"$VOCAB_PATH\" \
        -c \"$CONFIG_YAML\" \
        -m \"$VIDEO_PATH\" \
        --no-sleep --auto-term \
        --eval-log-dir \"$EVAL_LOG_DIR\" \
        --map-db-out \"$MAP_DB_OUT\" \
        --pc-out \"$PC_OUT\" \
        --kf-out \"$KF_OUT\" \
        --viewer none
    "

echo "=== [1/3] SLAM finished ==="

# ----- 3. Step 2: 等待 SLAM 输出 -----
echo "Waiting for SLAM output: $PC_OUT"
timeout=1800  # seconds
interval=10
t=0
while [ ! -f "$PC_OUT" ]; do
    if [ "$t" -ge "$timeout" ]; then
        echo "❌ Timeout waiting for SLAM output!"
        exit 1
    fi
    sleep $interval
    t=$((t+interval))
done
echo "[✓] SLAM output detected."

# ----- 4. Step 3: 跑UNav-mapper的后处理（切片、特征、匹配、三角化） -----
echo "=== [2/3] Running UNav mapping pipeline ... ==="
docker run --gpus all --rm \
    -v $DATA_ROOT:/data \
    unav-mapper \
    python main_mapping_pipeline_docker.py \
      /data/temp \
      /data/data \
      $FEATURE_MODEL \
      $PLACE \
      $BUILDING \
      $FLOOR

echo "=== [3/3] All mapping steps finished ==="
