#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

IMAGE="${IMAGE:-lfm2.5-8b-a1b}"
PLATFORM="${PLATFORM:-linux/arm64}"
MODEL_REPO="${MODEL_REPO:-LiquidAI/LFM2.5-8B-A1B-GGUF}"
MODEL_FILE="${MODEL_FILE:-LFM2.5-8B-A1B-Q4_K_M.gguf}"
PROMPT="${PROMPT:-あなたは誰ですか？日本語で短く答えてください。}"
N_PREDICT="${N_PREDICT:-128}"
MODEL_NGL="${MODEL_NGL:-auto}"
LLAMA_CPP_RELEASE_TAG="${LLAMA_CPP_RELEASE_TAG:-prism-b8846-d104cf1}"
LLAMA_CPP_ASSET="${LLAMA_CPP_ASSET:-llama-prism-b8846-d104cf1-bin-ubuntu-vulkan-arm64.tar.gz}"

build_args=(
  --platform "${PLATFORM}"
  --build-arg "TARGETPLATFORM=${PLATFORM}"
  --build-arg "MODEL_REPO=${MODEL_REPO}"
  --build-arg "MODEL_FILE=${MODEL_FILE}"
  --build-arg "LLAMA_CPP_RELEASE_TAG=${LLAMA_CPP_RELEASE_TAG}"
  --build-arg "LLAMA_CPP_ASSET=${LLAMA_CPP_ASSET}"
)

if [ "${NO_CACHE:-0}" = "1" ]; then
  build_args+=(--no-cache)
fi

if [ -n "${BASE_IMAGE:-}" ]; then
  build_args+=(--build-arg "BASE_IMAGE=${BASE_IMAGE}")
fi

docker build "${build_args[@]}" -t "${IMAGE}" .

run_flags=(--rm)
if [ -t 0 ] && [ -t 1 ]; then
  run_flags+=(-it)
fi

SERVER="${SERVER:-0}"
PORT="${PORT:-8080}"

new_args=()
for arg in "$@"; do
  if [ "$arg" = "--server" ]; then
    SERVER=1
  else
    new_args+=("$arg")
  fi
done

if [ "${SERVER}" = "1" ]; then
  docker run "${run_flags[@]}" \
    --platform "${PLATFORM}" \
    --runtime nvidia \
    --network host \
    -e NVIDIA_VISIBLE_DEVICES=all \
    -e NVIDIA_DRIVER_CAPABILITIES=all \
    "${IMAGE}" /opt/llama/llama-server \
      -m "/models/lfm2.5-8b-a1b/${MODEL_FILE}" \
      -ngl "${MODEL_NGL}" \
      --host 0.0.0.0 \
      --port "${PORT}" \
      "${new_args[@]}"
else
  extra_args=("${new_args[@]}")
  if [ "${#extra_args[@]}" -eq 0 ]; then
    extra_args=(--single-turn -n "${N_PREDICT}")
  fi

  docker run "${run_flags[@]}" \
    --platform "${PLATFORM}" \
    --runtime nvidia \
    --network host \
    -e NVIDIA_VISIBLE_DEVICES=all \
    -e NVIDIA_DRIVER_CAPABILITIES=all \
    "${IMAGE}" /opt/llama/llama-cli \
      -m "/models/lfm2.5-8b-a1b/${MODEL_FILE}" \
      -p "${PROMPT}" \
      -ngl "${MODEL_NGL}" \
      --chat-template chatml \
      "${extra_args[@]}"
fi
