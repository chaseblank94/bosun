#!/bin/bash

# ==============================================================================
# Bosun Upgrade Command
# Upgrades packages, homebrew casks, and tools installed on the machine.
# ==============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
  echo "Usage: bosun upgrade"
  echo ""
  echo "Upgrades system packages, developer runtimes, and applications via Homebrew."
  exit 0
fi

echo -e "\n${BOLD}========================================================================${NC}"
echo -e "${BOLD}                 Upgrading Installed Developer Packages                  ${NC}"
echo -e "${BOLD}========================================================================${NC}\n"

if ! command -v brew >/dev/null 2>&1; then
  echo -e "${RED}[ERROR]${NC} Homebrew is not installed. Run 'bosun install homebrew' first." >&2
  exit 1
fi

echo -e "${BLUE}[STEP 1/3]${NC} Updating Homebrew formulae & casks..."
brew update

echo -e "\n${BLUE}[STEP 2/3]${NC} Upgrading outdated packages..."
brew upgrade

echo -e "\n${BLUE}[STEP 3/3]${NC} Cleaning up old versions and cache..."
brew cleanup -s

# Check if Ollama is installed and report
if command -v ollama >/dev/null 2>&1; then
  echo -e "\n${BLUE}[AI TOOLS]${NC} Ollama is installed."
fi

echo -e "\n${GREEN}${BOLD}✓ System upgrade complete!${NC}\n"