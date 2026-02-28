#!/usr/bin/env bash
set -euo pipefail

# Startup script for Vast serverless worker image.
# Expects vLLM available in template image.

MODEL_NAME="${MODEL_NAME:-glm-5-fp8}"
HF_MODEL="${HF_MODEL:-zai-org/GLM-5-FP8}"
MODEL_SERVER_PORT="${MODEL_SERVER_PORT:-18000}"
MODEL_CACHE_DIR="${MODEL_CACHE_DIR:-/workspace/hf_cache}"
GPU_MEMORY_UTIL="${GPU_MEMORY_UTIL:-0.85}"
TP_SIZE="${TP_SIZE:-8}"
MAX_MODEL_LEN="${MAX_MODEL_LEN:-32768}"

mkdir -p "$MODEL_CACHE_DIR"

echo "Starting vLLM model=${HF_MODEL} served_model=${MODEL_NAME} port=${MODEL_SERVER_PORT}"
vllm serve "$HF_MODEL" \
  --tensor-parallel-size "$TP_SIZE" \
  --gpu-memory-utilization "$GPU_MEMORY_UTIL" \
  --speculative-config.method mtp \
  --speculative-config.num_speculative_tokens 1 \
  --tool-call-parser glm47 \
  --reasoning-parser glm45 \
  --enable-auto-tool-choice \
  --served-model-name "$MODEL_NAME" \
  --host 127.0.0.1 \
  --port "$MODEL_SERVER_PORT" \
  --trust-remote-code \
  --max-model-len "$MAX_MODEL_LEN" \
  --enable-prefix-caching \
  --download-dir "$MODEL_CACHE_DIR" &

# Keep container alive for serverless runtime supervisor.
tail -f /dev/null

