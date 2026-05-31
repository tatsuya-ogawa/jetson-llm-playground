#!/usr/bin/env bash
# setup_jetson.sh
# Sets up Docker, NVIDIA Container Toolkit, and configures the default GPU runtime on NVIDIA Jetson.

set -euo pipefail

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Jetson Docker & GPU Runtime Setup ===${NC}"

# 1. Check if running with sudo/root permissions
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}Error: This script must be run with sudo/root permissions.${NC}"
  echo -e "Usage: sudo ./setup_jetson.sh"
  exit 1
fi

# Get the actual user (since we are running with sudo)
ACTUAL_USER="${SUDO_USER:-$USER}"

# 2. Check and Install Docker
if ! command -v docker &>/dev/null; then
  echo -e "${YELLOW}Docker not found. Installing Docker...${NC}"
  apt-get update
  apt-get install -y docker.io
else
  echo -e "${GREEN}✔ Docker is already installed.${NC}"
fi

# Enable and start Docker service
systemctl enable docker
systemctl start docker

# 3. Check and Install NVIDIA Container Toolkit
if ! dpkg -s nvidia-container-toolkit &>/dev/null; then
  echo -e "${YELLOW}nvidia-container-toolkit not found. Installing...${NC}"
  apt-get update
  apt-get install -y nvidia-container-toolkit
else
  echo -e "${GREEN}✔ nvidia-container-toolkit is already installed.${NC}"
fi

# 4. Configure default runtime in /etc/docker/daemon.json
DAEMON_JSON="/etc/docker/daemon.json"
echo -e "${YELLOW}Configuring Docker default runtime to 'nvidia'...${NC}"

# Configure NVIDIA Container Toolkit runtime
nvidia-ctk runtime configure --runtime=docker

# Ensure "default-runtime": "nvidia" is set in daemon.json
if [ -f "$DAEMON_JSON" ]; then
  # Install jq if not installed to parse daemon.json cleanly
  if ! command -v jq &>/dev/null; then
    echo -e "${YELLOW}Installing jq to configure Docker daemon.json safely...${NC}"
    apt-get update && apt-get install -y jq
  fi

  # Apply the default-runtime key safely
  jq '. + {"default-runtime": "nvidia"}' "$DAEMON_JSON" > "${DAEMON_JSON}.tmp"
  mv "${DAEMON_JSON}.tmp" "$DAEMON_JSON"
else
  # Create a fresh daemon.json if it doesn't exist
  cat <<EOF > "$DAEMON_JSON"
{
    "default-runtime": "nvidia",
    "runtimes": {
        "nvidia": {
            "path": "nvidia-container-runtime",
            "runtimeArgs": []
        }
    }
}
EOF
fi

# 5. Restart Docker daemon
echo -e "${YELLOW}Restarting Docker daemon...${NC}"
systemctl daemon-reload
systemctl restart docker

# 6. Add actual user to docker group
if getent group docker > /dev/null; then
  echo -e "${YELLOW}Adding user '${ACTUAL_USER}' to the 'docker' group...${NC}"
  usermod -aG docker "$ACTUAL_USER"
  echo -e "${GREEN}✔ User '${ACTUAL_USER}' added to the 'docker' group.${NC}"
else
  echo -e "${RED}Warning: 'docker' group does not exist. Skipping group addition.${NC}"
fi

echo -e "\n${GREEN}=== Setup Completed Successfully! ===${NC}"
echo -e "${YELLOW}Please log out and log back in, or run 'newgrp docker' to apply group changes without logging out.${NC}"
echo -e "You can verify the setup by running:"
echo -e "  docker info | grep -i runtime"
echo -e "It should output: 'Default Runtime: nvidia'\n"
