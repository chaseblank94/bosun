#!/bin/bash

# ==============================================================================
# Bosun Update Command
# Pulls the latest commits for Bosun from git.
# ==============================================================================

if [ -z "$BOSUN_DIR" ]; then
  BOSUN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
  echo "Usage: bosun update"
  echo ""
  echo "Fetches and applies the latest updates for Bosun from git."
  exit 0
fi

echo -e "${BLUE}[INFO]${NC} Checking for updates in $BOSUN_DIR..."

if ! git -C "$BOSUN_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo -e "${YELLOW}[WARN]${NC} Bosun directory is not currently tracked by git."
  echo "Unable to auto-update via git pull."
  exit 1
fi

echo -e "${BLUE}--> Pulling latest changes from remote...${NC}"
if git -C "$BOSUN_DIR" pull --rebase; then
  # Reload config if available
  if [ -f "$BOSUN_DIR/config/bosun.config" ]; then
    source "$BOSUN_DIR/config/bosun.config"
  fi
  chmod +x "$BOSUN_DIR/library/"*.sh 2>/dev/null || true
  chmod +x "$BOSUN_DIR/install.sh" 2>/dev/null || true
  echo -e "\n${GREEN}${BOLD}✓ Bosun successfully updated! (Version: ${VERSION:-v1.0})${NC}"
else
  echo -e "\n${RED}[ERROR]${NC} Failed to pull updates. Please check your git status or remote connection." >&2
  exit 1
fi