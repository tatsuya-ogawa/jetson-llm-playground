ARG TARGETPLATFORM=linux/arm64
ARG BASE_IMAGE=ubuntu:24.04
FROM --platform=${TARGETPLATFORM} ${BASE_IMAGE}

SHELL ["/bin/bash", "-lc"]

ARG MODEL_REPO=mosh-hf/llm-jp-4-8b-instruct-GGUF
ARG MODEL_FILE=llm-jp-4-8b-instruct-Q4_K_M.gguf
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
    && mkdir -p /models/llm-jp \
    && hf download "${MODEL_REPO}" "${MODEL_FILE}" \
      --local-dir /models/llm-jp

WORKDIR /workspace

CMD ["/opt/llama/llama-completion", "-m", "/models/llm-jp/llm-jp-4-8b-instruct-Q4_K_M.gguf", "-p", "<|start|>system<|message|>あなたは日本語で簡潔に答えるアシスタントです。<|end|><|start|>user<|message|>あなたは誰ですか？日本語で短く答えてください。<|end|><|start|>assistant<|channel|>final<|message|>", "-no-cnv", "--no-warmup", "--simple-io", "-n", "128", "-ngl", "auto"]
