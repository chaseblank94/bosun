#!/bin/bash

# ==============================================================================
# Bosun - Initial Setup Installer
# Sets up Homebrew, dependencies, configured developer tools, and the CLI alias.
# ==============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export BOSUN_DIR="$SCRIPT_DIR"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "\n${BOLD}========================================================================${NC}"
echo -e "${BOLD}                 ⚓ Starting Bosun Setup & Outfitting                   ${NC}"
echo -e "${BOLD}========================================================================${NC}\n"

# Step 1: Check for Xcode Command Line Tools or Xcode.app
echo -e "${BLUE}[STEP 1/4]${NC} Checking for Xcode Command Line Tools..."
if ! xcode-select -p >/dev/null 2>&1 && [ ! -d "/Applications/Xcode.app" ]; then
  echo -e "${YELLOW}[!] Xcode Command Line Tools not detected.${NC}"
  echo -e "${CYAN}--> Requesting installation of Xcode Command Line Tools...${NC}"
  xcode-select --install || true
  echo -e "${YELLOW}Please complete the Command Line Tools installation and rerun this script.${NC}"
  exit 1
else
  echo -e "${GREEN}[OK]${NC} Xcode / Command Line Tools detected."
fi

# Step 2: Check / Install Homebrew
echo -e "\n${BLUE}[STEP 2/4]${NC} Checking for Homebrew..."
if ! command -v brew >/dev/null 2>&1; then
  echo -e "${YELLOW}[!] Homebrew is not installed.${NC}"
  echo -e "${CYAN}--> Installing Homebrew...${NC}"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ -d "/opt/homebrew/bin" ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -d "/usr/local/bin/brew" ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  echo -e "${GREEN}[OK]${NC} Homebrew installed."
else
  echo -e "${GREEN}[OK]${NC} Homebrew is already installed."
fi

# Step 3: Load Configuration and Install Developer Tools
echo -e "\n${BLUE}[STEP 3/4]${NC} Installing developer tools and applications..."
if [ -f "$SCRIPT_DIR/config/bosun.config" ]; then
  source "$SCRIPT_DIR/config/bosun.config"
  echo -e "${BLUE}[INFO]${NC} Loaded configuration (Bosun $VERSION)."
else
  echo -e "${YELLOW}[WARN]${NC} Config file not found at $SCRIPT_DIR/config/bosun.config. Using defaults."
fi

# Run the installer library
chmod +x "$SCRIPT_DIR/library/"*.sh 2>/dev/null || true
"$SCRIPT_DIR/library/install.sh" all

# Step 4: Register bosun alias in ~/.zshrc (and ~/.bashrc if present)
echo -e "\n${BLUE}[STEP 4/4]${NC} Configuring 'bosun' CLI alias..."
BOSUN_EXEC="$SCRIPT_DIR/library/bosun.sh"
ALIAS_LINE="alias bosun='$BOSUN_EXEC'"

configure_alias() {
  local rc_file="$1"
  if [ -e "$rc_file" ]; then
    # Resolve physical target if rc_file is a symlink to preserve dotfiles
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

    # Clean up legacy bootstrap alias if present
    if grep -q "alias bootstrap=" "$target_file" 2>/dev/null; then
      sed -i.bak '/# Developer Bootstrap CLI/d' "$target_file" 2>/dev/null || true
      sed -i.bak '/alias bootstrap=/d' "$target_file" && rm -f "${target_file}.bak"
    fi

    if grep -q "alias bosun=" "$target_file" 2>/dev/null; then
      # Replace existing alias
      sed -i.bak "s|alias bosun=.*|$ALIAS_LINE|" "$target_file" && rm -f "${target_file}.bak"
      echo -e "${GREEN}[OK]${NC} Updated bosun alias in $rc_file."
    else
      echo "" >> "$target_file"
      echo "# Bosun Developer Assistant CLI" >> "$target_file"
      echo "$ALIAS_LINE" >> "$target_file"
      echo -e "${GREEN}[OK]${NC} Added bosun alias to $rc_file."
    fi
  fi
}

configure_alias "$HOME/.zshrc"
if [ -f "$HOME/.bashrc" ]; then
  configure_alias "$HOME/.bashrc"
fi

echo -e "\n${BOLD}========================================================================${NC}"
echo -e "${GREEN}${BOLD}🎉 Bosun Setup Complete! All hands on deck.${NC}"
echo -e "${BOLD}========================================================================${NC}"
echo -e "You can now run commands like:"
echo -e "  ${CYAN}bosun list${NC}             - View all available CLI commands"
echo -e "  ${CYAN}bosun install list${NC}     - View status of all developer tools"
echo -e "  ${CYAN}bosun install <tool>${NC}   - Install any tool individually"
echo -e "  ${CYAN}bosun help${NC}             - Open the manual"
echo -e "\n${YELLOW}Note:${NC} Run ${CYAN}source ~/.zshrc${NC} or open a new terminal tab to use the ${CYAN}bosun${NC} command.\n"
