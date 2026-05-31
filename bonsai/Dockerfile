ARG TARGETPLATFORM=linux/arm64
ARG BASE_IMAGE=ubuntu:24.04
FROM --platform=${TARGETPLATFORM} ${BASE_IMAGE}

SHELL ["/bin/bash", "-lc"]

ARG BONSAI_FAMILY=bonsai
ARG BONSAI_MODEL=1.7B
ARG BONSAI_DEMO_REPO=https://github.com/PrismML-Eng/Bonsai-demo.git
ARG BONSAI_DEMO_REF=
ARG CUDA_ARCHS=
ARG BUILD_LLAMA_FROM_SOURCE=0
ARG LLAMA_CPP_RELEASE_TAG=prism-b8846-d104cf1
ARG LLAMA_CPP_ASSET=
ARG LLAMA_CPP_CUDA_TAG=

ENV DEBIAN_FRONTEND=noninteractive \
    BONSAI_FAMILY=${BONSAI_FAMILY} \
    BONSAI_MODEL=${BONSAI_MODEL} \
    BONSAI_SKIP_MLX=1 \
    LLAMA_CPP_RELEASE_TAG=${LLAMA_CPP_RELEASE_TAG} \
    LLAMA_CPP_ASSET=${LLAMA_CPP_ASSET} \
    LLAMA_CPP_CUDA_TAG=${LLAMA_CPP_CUDA_TAG}

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    patchelf \
    pkg-config \
    python3 \
    python3-pip \
    python3-venv \
    libdrm2 \
    libegl1 \
    libglvnd0 \
    libgomp1 \
    libvulkan1 \
    libxext6 \
    libxfixes3 \
    libxrandr2 \
    libxrender1 \
    vulkan-tools \
    wget \
    && rm -rf /var/lib/apt/lists/*

RUN if [ -n "${BONSAI_DEMO_REF}" ]; then \
      git clone --depth 1 --branch "${BONSAI_DEMO_REF}" "${BONSAI_DEMO_REPO}" /Bonsai-demo; \
    else \
      git clone --depth 1 "${BONSAI_DEMO_REPO}" /Bonsai-demo; \
    fi

WORKDIR /Bonsai-demo
RUN chmod +x ./setup.sh ./scripts/*.sh \
    && ./setup.sh \
    && if [ "${BUILD_LLAMA_FROM_SOURCE}" = "1" ] && command -v nvcc >/dev/null 2>&1; then \
         if [ -n "${CUDA_ARCHS}" ]; then \
           ./scripts/build_cuda_linux.sh --archs "${CUDA_ARCHS}" --output cuda; \
         else \
           ./scripts/build_cuda_linux.sh --output cuda; \
         fi; \
       else \
         echo "Using downloaded llama.cpp release binaries."; \
       fi

CMD ["./scripts/run_llama.sh", "-p", "Who are you?"]
