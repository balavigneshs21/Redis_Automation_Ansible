#!/bin/bash
set -e

echo "Setting up dependencies for Redis Cluster Tool..."

# Check OS
OS="$(uname -s)"
echo "OS: $OS"

if [ "$OS" = "Linux" ]; then
    echo "Installing packages (apt)..."
    sudo apt-get update -qq
    sudo apt-get install -y python3 python3-pip ansible -qq
    
    if ! command -v docker &> /dev/null; then
        echo "Docker not found, installing..."
        sudo apt-get install -y docker.io docker-compose -qq
        sudo usermod -aG docker $USER
        echo "Note: You might need to log out and back in for Docker group changes to take effect."
    fi

elif [ "$OS" = "Darwin" ]; then
    echo "Using Homebrew for macOS setup..."
    if ! command -v brew &> /dev/null; then
        echo "Please install Homebrew first: https://brew.sh/"
        exit 1
    fi
    brew install ansible docker-compose
else
    echo "Unsupported OS. Please install Python, Ansible, and Docker manually."
    exit 1
fi

# Install redis-py
echo "Installing redis-py library..."
# Use --break-system-packages if we're on a newer system that requires it
if python3 -m pip install --help | grep -q "break-system-packages"; then
    python3 -m pip install redis --quiet --break-system-packages
else
    python3 -m pip install redis --quiet
fi

# Ensure redis-tool is executable
chmod +x "$(dirname "$0")/redis-tool"

echo "Done! You're ready to use redis-tool."
