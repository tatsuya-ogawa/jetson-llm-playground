# LLM Hello World

Small Docker-based launchers for trying local LLMs on Jetson.

## Features

- 🐳 **Docker-Ready**: Run local LLMs cleanly inside containerized environments.
- 🤖 **Pre-configured LLMs**: Instantly try out popular modern open-weight LLMs (Qwen 3.5, Gemma 4, LLM-JP, Bonsai, LFM, etc.).
- **Build-Free with llama.cpp Vulkan Support**: Thanks to the latest llama.cpp Vulkan backend, you can run these LLMs locally on your Jetson without any manual compilation.

## Jetson Pre-setup (Prerequisites)

Before running any models, ensure your Jetson is set up with Docker and the NVIDIA Container Toolkit to enable GPU acceleration inside containers.

We have provided a pre-setup script to automate this configuration for you:

```bash
# Run the pre-setup helper script (requires sudo/root)
sudo ./setup_jetson.sh

# Log out and log back in, or run the following to apply docker group changes:
newgrp docker
```

Alternatively, you can manually configure the system:
1. Install `nvidia-container-toolkit` if not already present.
2. Configure Docker to use `nvidia` as the default runtime by setting `"default-runtime": "nvidia"` in `/etc/docker/daemon.json`.
3. Restart the Docker daemon (`sudo systemctl restart docker`).
4. Add your user to the `docker` group (`sudo usermod -aG docker $USER`).

You can verify that Docker is set up correctly by running:
```bash
docker info | grep -i runtime
```
It should print: `Default Runtime: nvidia`

---

## Bonsai

```bash
cd bonsai
./run.sh
```

Short smoke test:

```bash
cd bonsai
N_PREDICT=32 ./run.sh
```

## Qwen 2.5

```bash
cd qwen2.5
./run.sh
```

Short smoke test:

```bash
cd qwen2.5
N_PREDICT=32 ./run.sh
```

## Qwen 3.5

```bash
cd qwen3.5
./run.sh
```

Short smoke test:

```bash
cd qwen3.5
N_PREDICT=32 ./run.sh
```

## LLM-JP

```bash
cd llm-jp
./run.sh
```

Short smoke test:

```bash
cd llm-jp
N_PREDICT=32 ./run.sh
```

LLM-JP uses `MODEL_NGL=auto` by default so llama.cpp can fit GPU offload to the
Jetson's available memory.

## Gemma 4 E4B

```bash
cd gemma4-e4b
./run.sh
```

Short smoke test:

```bash
cd gemma4-e4b
N_PREDICT=32 ./run.sh
```

Gemma 4 E4B uses `MODEL_NGL=auto` and `--chat-template gemma` by default.

## LFM 2.5 8B A1B

```bash
cd lfm2.5-8b-a1b
./run.sh
```

Short smoke test:

```bash
cd lfm2.5-8b-a1b
N_PREDICT=32 ./run.sh
```

LFM 2.5 8B A1B uses `MODEL_NGL=auto` and `--chat-template chatml` by default.

---

## Universal Server Mode

All model runner scripts (`run.sh`) in this repository support a **Universal Server Mode**! You can launch any model as an OpenAI-compatible HTTP API server (along with a lightweight chat Web UI) by passing the `--server` flag or setting the `SERVER=1` environment variable.

```bash
# Launch LFM 2.5 in server mode on port 8080 (default)
cd lfm2.5-8b-a1b/
./run.sh --server
```

You can customize the port by setting the `PORT` environment variable:
```bash
# Run server mode on port 9000
PORT=9000 ./run.sh --server
```

