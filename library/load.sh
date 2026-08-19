#!/bin/bash

# ==============================================================================
# Bosun Load Command
# Git clone helper to quickly clone repositories from GitLab, GitHub, or custom URLs.
# ==============================================================================

if [ -z "$BOSUN_DIR" ]; then
  BOSUN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi

if [ -f "$BOSUN_DIR/config/bosun.config" ]; then
  source "$BOSUN_DIR/config/bosun.config"
fi

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

REPO_INPUT="$1"
TARGET_DIR="$2"

if [ -z "$REPO_INPUT" ] || [ "$REPO_INPUT" = "-h" ] || [ "$REPO_INPUT" = "--help" ]; then
  echo "Usage: bosun load <repo-path | url> [target-directory]"
  echo ""
  echo "Clones a git repository into the current or specified directory."
  echo ""
  echo "Examples:"
  echo "  bosun load user/my-project"
  echo "  bosun load git@gitlab.com:team/backend-service.git"
  echo "  bosun load https://github.com/my-org/frontend.git custom-folder"
  echo ""
  echo "Configuration:"
  echo "  Configured GITLAB_HOST: ${GITLAB_HOST:-gitlab.com}"
  exit 0
fi

# Security: Prevent git argument injection
if [[ "$REPO_INPUT" =~ ^- ]]; then
  echo -e "${RED}[ERROR]${NC} Invalid repository parameter '$REPO_INPUT'." >&2
  exit 1
fi

# Determine Clone URL
CLONE_URL=""
if [[ "$REPO_INPUT" =~ ^https?:// ]] || [[ "$REPO_INPUT" =~ ^git@ ]]; then
  CLONE_URL="$REPO_INPUT"
else
  # Short format provided: group/project
  HOST="${GITLAB_HOST:-gitlab.com}"
  CLONE_URL="git@${HOST}:${REPO_INPUT}.git"
fi

echo -e "${BLUE}[INFO]${NC} Cloning repository: ${CYAN}${CLONE_URL}${NC}..."

if [ -n "$TARGET_DIR" ]; then
  git clone -- "$CLONE_URL" "$TARGET_DIR"
else
  git clone -- "$CLONE_URL"
fi

if [ $? -eq 0 ]; then
  echo -e "${GREEN}${BOLD}✓ Successfully cloned repository!${NC}"
else
  echo -e "${RED}[ERROR]${NC} Failed to clone ${CLONE_URL}." >&2
  exit 1
fi