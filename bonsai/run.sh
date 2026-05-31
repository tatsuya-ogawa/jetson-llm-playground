#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

IMAGE="${IMAGE:-bonsai}"
PLATFORM="${PLATFORM:-linux/arm64}"
BONSAI_FAMILY="${BONSAI_FAMILY:-bonsai}"
BONSAI_MODEL="${BONSAI_MODEL:-1.7B}"
PROMPT="${PROMPT:-Who are you?}"
extra_args=("$@")
if [ "$#" -eq 0 ]; then
  extra_args=(--single-turn -n "${N_PREDICT:-128}")
fi

build_args=(
  --platform "${PLATFORM}"
  --build-arg "BONSAI_FAMILY=${BONSAI_FAMILY}"
  --build-arg "BONSAI_MODEL=${BONSAI_MODEL}"
  --build-arg "TARGETPLATFORM=${PLATFORM}"
)

if [ "${NO_CACHE:-0}" = "1" ]; then
  build_args+=(--no-cache)
fi

if [ -n "${BASE_IMAGE:-}" ]; then
  build_args+=(--build-arg "BASE_IMAGE=${BASE_IMAGE}")
fi

if [ -n "${BONSAI_DEMO_REPO:-}" ]; then
  build_args+=(--build-arg "BONSAI_DEMO_REPO=${BONSAI_DEMO_REPO}")
fi

if [ -n "${BONSAI_DEMO_REF:-}" ]; then
  build_args+=(--build-arg "BONSAI_DEMO_REF=${BONSAI_DEMO_REF}")
fi

if [ -n "${CUDA_ARCHS:-}" ]; then
  build_args+=(--build-arg "CUDA_ARCHS=${CUDA_ARCHS}")
fi

if [ -n "${LLAMA_CPP_RELEASE_TAG:-}" ]; then
  build_args+=(--build-arg "LLAMA_CPP_RELEASE_TAG=${LLAMA_CPP_RELEASE_TAG}")
fi

if [ -n "${LLAMA_CPP_ASSET:-}" ]; then
  build_args+=(--build-arg "LLAMA_CPP_ASSET=${LLAMA_CPP_ASSET}")
fi

if [ -n "${LLAMA_CPP_CUDA_TAG:-}" ]; then
  build_args+=(--build-arg "LLAMA_CPP_CUDA_TAG=${LLAMA_CPP_CUDA_TAG}")
fi

docker build "${build_args[@]}" -t "${IMAGE}" .

run_flags=(--rm)
if [ -t 0 ] && [ -t 1 ]; then
  run_flags+=(-it)
fi

docker run "${run_flags[@]}" \
  --platform "${PLATFORM}" \
  --runtime nvidia \
  --network host \
  -e NVIDIA_VISIBLE_DEVICES=all \
  -e NVIDIA_DRIVER_CAPABILITIES=all \
  -e BONSAI_FAMILY="${BONSAI_FAMILY}" \
  -e BONSAI_MODEL="${BONSAI_MODEL}" \
  -e BONSAI_NGL="${BONSAI_NGL:-99}" \
  "${IMAGE}" ./scripts/run_llama.sh -p "${PROMPT}" "${extra_args[@]}"
