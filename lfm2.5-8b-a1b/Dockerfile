ARG TARGETPLATFORM=linux/arm64
ARG BASE_IMAGE=ubuntu:24.04
FROM --platform=${TARGETPLATFORM} ${BASE_IMAGE}

SHELL ["/bin/bash", "-lc"]

ARG MODEL_REPO=LiquidAI/LFM2.5-8B-A1B-GGUF
ARG MODEL_FILE=LFM2.5-8B-A1B-Q4_K_M.gguf
ARG LLAMA_CPP_RELEASE_TAG=prism-b8846-d104cf1
ARG LLAMA_CPP_ASSET=llama-prism-b8846-d104cf1-bin-ubuntu-vulkan-arm64.tar.gz

ENV DEBIAN_FRONTEND=noninteractive \
    MODEL_REPO=${MODEL_REPO} \
    MODEL_FILE=${MODEL_FILE} \
    PATH=/opt/venv/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    python3 \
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
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/llama \
    && curl -L --fail \
      "https://github.com/PrismML-Eng/llama.cpp/releases/download/${LLAMA_CPP_RELEASE_TAG}/${LLAMA_CPP_ASSET}" \
      -o /tmp/llama.tar.gz \
    && tar -xzf /tmp/llama.tar.gz -C /opt/llama --strip-components=1 \
    && rm -f /tmp/llama.tar.gz

RUN python3 -m venv /opt/venv \
    && pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir "huggingface-hub>=1.5.0" \
    && mkdir -p /models/lfm2.5-8b-a1b \
    && hf download "${MODEL_REPO}" "${MODEL_FILE}" \
      --local-dir /models/lfm2.5-8b-a1b

WORKDIR /workspace

CMD ["/opt/llama/llama-cli", "-m", "/models/lfm2.5-8b-a1b/LFM2.5-8B-A1B-Q4_K_M.gguf", "-p", "あなたは誰ですか？日本語で短く答えてください。", "--single-turn", "-n", "128", "-ngl", "auto", "--chat-template", "chatml"]
