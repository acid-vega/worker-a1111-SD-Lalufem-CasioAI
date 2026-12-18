#!/usr/bin/env bash
set -e

# ---------------------------------------------------------------------------- #
#                         Download CivitAI Model                              #
# ---------------------------------------------------------------------------- #

MODEL_PATH="/model.ckpt"
CIVITAI_MODEL_ID="2071084"


if [ ! -f "$MODEL_PATH" ]; then
    echo "Downloading model from CivitAI..."

    if [ -z "$CIVITAI_TOKEN" ]; then
        echo "ERROR: CIVITAI_TOKEN is missing!"
        exit 1
    fi

    if [ -z "$CIVITAI_MODEL_ID" ]; then
        echo "ERROR: CIVITAI_MODEL_ID is missing!"
        exit 1
    fi

    curl -fL \
        --retry 3 \
        -H "Authorization: Bearer ${CIVITAI_TOKEN}" \
        "https://civitai.com/api/download/models/${CIVITAI_MODEL_ID}" \
        -o "${MODEL_PATH}.part"

    mv "${MODEL_PATH}.part" "$MODEL_PATH"

    echo "Model downloaded successfully!"
else
    echo "Model already exists. Skipping download."
fi

# ---------------------------------------------------------------------------- #
#                              Start WebUI                                     #
# ---------------------------------------------------------------------------- #

echo "Worker Initiated"

echo "Starting WebUI API"

TCMALLOC="$(ldconfig -p | grep -Po "libtcmalloc.so.\d" | head -n 1)"
export LD_PRELOAD="${TCMALLOC}"
export PYTHONUNBUFFERED=true

python /stable-diffusion-webui/webui.py \
  --xformers \
  --no-half-vae \
  --skip-python-version-check \
  --skip-torch-cuda-test \
  --skip-install \
  --ckpt ${MODEL_PATH} \
  --opt-sdp-attention \
  --disable-safe-unpickle \
  --port 3000 \
  --api \
  --nowebui \
  --skip-version-check \
  --no-hashing \
  --no-download-sd-model &

echo "Starting RunPod Handler"
python -u /handler.py
