#!/usr/bin/env bash
#
# setup-rancher-docker-socket.sh
# Ensures Docker socket symlink exists for Neon Local Connect extension
#
# Rancher Desktop uses ~/.rd/docker.sock instead of /var/run/docker.sock.
# This script checks the configuration and provides the necessary commands
# to create the symlink if needed, without using sudo itself.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Paths
RANCHER_SOCKET="$HOME/.rd/docker.sock"
DOCKER_SOCKET="/var/run/docker.sock"

echo "🔧 Checking Docker socket for Neon Local Connect extension..."

# Check if Rancher Desktop socket exists
if [ ! -S "$RANCHER_SOCKET" ]; then
    echo -e "${RED}❌ Rancher Desktop socket not found at: $RANCHER_SOCKET${NC}"
    echo "Please ensure Rancher Desktop is installed and running."
    echo ""
    echo "To install Rancher Desktop:"
    echo "  brew install rancher"
    echo ""
    echo "Then open Rancher Desktop and ensure the container runtime is running."
    exit 1
fi

echo -e "${GREEN}✓${NC} Rancher Desktop socket found at: $RANCHER_SOCKET"

# Check if standard Docker socket exists
if [ -e "$DOCKER_SOCKET" ]; then
    # Socket exists, check if it's a symlink to Rancher
    if [ -L "$DOCKER_SOCKET" ]; then
        LINK_TARGET=$(readlink "$DOCKER_SOCKET")
        if [ "$LINK_TARGET" = "$RANCHER_SOCKET" ]; then
            echo -e "${GREEN}✓${NC} Docker socket symlink is already correctly configured."

            # Verify Docker is accessible
            if docker ps &> /dev/null; then
                echo -e "${GREEN}✓${NC} Docker is accessible and working. Setup complete! 🎉"
                exit 0
            else
                echo -e "${YELLOW}⚠️ Docker socket exists but the 'docker' command failed.${NC}"
                echo "This might be a permissions issue. Try restarting Rancher Desktop."
                exit 1
            fi
        else
            echo -e "${YELLOW}⚠️ Docker socket is a symlink but points to the wrong location: $LINK_TARGET${NC}"
            echo "It should point to: $RANCHER_SOCKET"
            echo ""
            echo "To fix this, please run the following command to remove the incorrect symlink:"
            echo -e "  ${YELLOW}sudo rm \"$DOCKER_SOCKET\"${NC}"
            echo ""
            echo "After running the command, re-run this script to continue."
            exit 1
        fi
    else
        # Socket exists but is not a symlink (possibly from Docker Desktop)
        echo -e "${YELLOW}⚠️ Docker socket exists but it is not a symlink.${NC}"
        echo "This can happen if you have Docker Desktop installed."
        echo ""
        echo "If you intend to use Rancher Desktop, you must first remove the existing socket."
        echo "Please run the following command:"
        echo -e "  ${YELLOW}sudo rm \"$DOCKER_SOCKET\"${NC}"
        echo ""
        echo "After running the command, re-run this script to continue."
        exit 1
    fi
else
    # Socket doesn't exist, provide the command to create the symlink
    echo -e "${YELLOW}⚠️ Standard Docker socket not found at: $DOCKER_SOCKET${NC}"
    echo "A symlink is needed to point to the Rancher Desktop socket."
    echo ""
    echo "Please run the following command to create the required symlink:"
    echo -e "  ${YELLOW}sudo ln -s \"$RANCHER_SOCKET\" \"$DOCKER_SOCKET\"${NC}"
    echo ""
    echo "After running the command, you can verify by running 'docker ps' or re-running this script."
    exit 0
fi