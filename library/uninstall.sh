#!/bin/bash

# ==============================================================================
# Bosun Uninstall Command
# Removes the bosun alias from shell profile files.
# ==============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
  echo "Usage: bosun uninstall"
  echo ""
  echo "Safely removes the bosun and bootstrap aliases from ~/.zshrc and ~/.bashrc."
  exit 0
fi

echo -e "\n${BOLD}========================================================================${NC}"
echo -e "${YELLOW}${BOLD}                     Uninstall Bosun CLI Alias                          ${NC}"
echo -e "${BOLD}========================================================================${NC}\n"

echo "This will remove the 'bosun' and 'bootstrap' CLI aliases from your shell configuration (~/.zshrc and ~/.bashrc)."
read -p "Are you sure you want to proceed? [y/N]: " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
  echo -e "${BLUE}Uninstallation cancelled.${NC}"
  exit 0
fi

remove_alias() {
  local rc_file="$1"
  if [ -e "$rc_file" ]; then
    # Resolve physical target if rc_file is a symlink
    local target_file="$rc_file"
    if [ -L "$rc_file" ]; then
      local link_target
      link_target="$(readlink "$rc_file" 2>/dev/null || true)"
      if [[ "$link_target" = /* ]]; then
        target_file="$link_target"
      elif [ -n "$link_target" ]; then
        target_file="$(cd "$(dirname "$rc_file")" && pwd)/$link_target"
      fi
    fi

    sed -i.bak '/# Bosun Developer Assistant CLI/d' "$target_file" 2>/dev/null || true
    sed -i.bak '/alias bosun=/d' "$target_file" 2>/dev/null || true
    sed -i.bak '/# Developer Bootstrap CLI/d' "$target_file" 2>/dev/null || true
    sed -i.bak '/alias bootstrap=/d' "$target_file" 2>/dev/null || true
    rm -f "${target_file}.bak"
    echo -e "${GREEN}[OK]${NC} Removed aliases from $rc_file."
  fi
}

remove_alias "$HOME/.zshrc"
remove_alias "$HOME/.bashrc"

echo -e "\n${GREEN}${BOLD}✓ Bosun alias uninstalled.${NC}"
echo -e "Restart your terminal or run ${BLUE}unalias bosun${NC} in your current shell.\n"
