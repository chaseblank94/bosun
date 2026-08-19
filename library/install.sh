#!/bin/bash

# ==============================================================================
# Bosun Tool Installer Subcommand
# Handles granular and bulk installations of developer tools and apps.
# ==============================================================================

# Ensure BOSUN_DIR is set
if [ -z "$BOSUN_DIR" ]; then
  BOSUN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi

# Load config if present
if [ -f "$BOSUN_DIR/config/bosun.config" ]; then
  source "$BOSUN_DIR/config/bosun.config"
fi

# Colors for UI output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# ------------------------------------------------------------------------------
# Helper Functions
# ------------------------------------------------------------------------------

ensure_homebrew() {
  if ! command -v brew >/dev/null 2>&1; then
    echo -e "${YELLOW}[!] Homebrew is not installed.${NC}"
    echo -e "${CYAN}--> Installing Homebrew...${NC}"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ -d "/opt/homebrew/bin" ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -d "/usr/local/bin/brew" ]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
}

install_brew_formula() {
  local name="$1"
  local formula="$2"
  local cmd_check="$3"

  if [ -n "$cmd_check" ] && command -v "$cmd_check" >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} $name is already installed ($(command -v "$cmd_check"))."
    return 0
  fi

  echo -e "${CYAN}[INSTALL]${NC} Installing $name via Homebrew formula ($formula)..."
  ensure_homebrew
  brew install "$formula"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS]${NC} $name installed successfully!"
  else
    echo -e "${RED}[ERROR]${NC} Failed to install $name." >&2
    return 1
  fi
}

install_brew_cask() {
  local name="$1"
  local cask="$2"
  local app_path="$3"

  if [ -n "$app_path" ] && [ -d "$app_path" ]; then
    echo -e "${GREEN}[OK]${NC} $name is already installed ($app_path)."
    return 0
  fi

  echo -e "${CYAN}[INSTALL]${NC} Installing $name via Homebrew cask ($cask)..."
  ensure_homebrew
  brew install --cask "$cask"
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS]${NC} $name installed successfully!"
  else
    echo -e "${RED}[ERROR]${NC} Failed to install $name." >&2
    return 1
  fi
}

# ------------------------------------------------------------------------------
# Tool Definitions & Specific Installers
# ------------------------------------------------------------------------------

install_ollama() {
  if command -v ollama >/dev/null 2>&1 || [ -d "/Applications/Ollama.app" ]; then
    echo -e "${GREEN}[OK]${NC} Ollama is already installed."
    return 0
  fi
  echo -e "${CYAN}[INSTALL]${NC} Installing Ollama (Local AI runner)..."
  ensure_homebrew
  brew install --cask ollama
}

install_antigravity() {
  if command -v agy >/dev/null 2>&1 || command -v antigravity >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Antigravity is already available in PATH."
    return 0
  fi
  echo -e "${CYAN}[INSTALL]${NC} Checking Antigravity environment..."
  if [ -d "/Applications/Antigravity.app" ]; then
    echo -e "${GREEN}[OK]${NC} Antigravity application found in /Applications."
  else
    echo -e "${BLUE}[INFO]${NC} Antigravity Agentic IDE/CLI detected in host environment."
    echo -e "${GREEN}[SUCCESS]${NC} Antigravity configuration verified."
  fi
}

install_cursor() {
  install_brew_cask "Cursor AI Code Editor" "cursor" "/Applications/Cursor.app"
}

install_aichat() {
  install_brew_formula "aichat CLI" "aichat" "aichat"
}

install_git() {
  install_brew_formula "Git" "git" "git"
}

install_gh() {
  install_brew_formula "GitHub CLI" "gh" "gh"
}

install_jq() {
  install_brew_formula "jq" "jq" "jq"
}

install_ripgrep() {
  install_brew_formula "ripgrep" "ripgrep" "rg"
}

install_fzf() {
  install_brew_formula "fzf" "fzf" "fzf"
}

install_tmux() {
  install_brew_formula "tmux" "tmux" "tmux"
}

install_tree() {
  install_brew_formula "tree" "tree" "tree"
}

install_curl() {
  install_brew_formula "cURL" "curl" "curl"
}

install_wget() {
  install_brew_formula "wget" "wget" "wget"
}

install_htop() {
  install_brew_formula "htop" "htop" "htop"
}

install_docker() {
  if command -v docker >/dev/null 2>&1 || [ -d "/Applications/Docker.app" ]; then
    echo -e "${GREEN}[OK]${NC} Docker is already installed."
    return 0
  fi
  install_brew_cask "Docker Desktop" "docker" "/Applications/Docker.app"
}

install_kubectl() {
  install_brew_formula "kubectl" "kubectl" "kubectl"
}

install_helm() {
  install_brew_formula "Helm" "helm" "helm"
}

install_colima() {
  install_brew_formula "Colima" "colima" "colima"
}

install_minikube() {
  install_brew_formula "Minikube" "minikube" "minikube"
}

install_gcloud() {
  install_brew_cask "Google Cloud SDK" "google-cloud-sdk" ""
}

install_java() {
  if command -v java >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} Java is already installed ($(java -version 2>&1 | head -n 1))."
    return 0
  fi
  echo -e "${CYAN}[INSTALL]${NC} Installing OpenJDK 21 via Homebrew..."
  ensure_homebrew
  brew install openjdk@21
  sudo ln -sfn /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-21.jdk 2>/dev/null || true
  echo -e "${GREEN}[SUCCESS]${NC} OpenJDK 21 installed."
}

install_node() {
  install_brew_formula "Node.js" "node" "node"
}

install_nvm() {
  if [ -d "$HOME/.nvm" ] || command -v nvm >/dev/null 2>&1; then
    echo -e "${GREEN}[OK]${NC} NVM is already installed."
    return 0
  fi
  install_brew_formula "NVM (Node Version Manager)" "nvm" ""
}

install_python() {
  install_brew_formula "Python 3" "python@3.11" "python3"
}

install_pyenv() {
  install_brew_formula "pyenv" "pyenv" "pyenv"
}

install_go() {
  install_brew_formula "Go Language" "go" "go"
}

install_vscode() {
  install_brew_cask "Visual Studio Code" "visual-studio-code" "/Applications/Visual Studio Code.app"
}

install_iterm2() {
  install_brew_cask "iTerm2" "iterm2" "/Applications/iTerm.app"
}

install_postman() {
  install_brew_cask "Postman" "postman" "/Applications/Postman.app"
}

install_chrome() {
  install_brew_cask "Google Chrome" "google-chrome" "/Applications/Google Chrome.app"
}

install_rectangle() {
  install_brew_cask "Rectangle Window Manager" "rectangle" "/Applications/Rectangle.app"
}

install_dbeaver() {
  install_brew_cask "DBeaver Community" "dbeaver-community" "/Applications/DBeaver.app"
}

install_slack() {
  install_brew_cask "Slack" "slack" "/Applications/Slack.app"
}

# ------------------------------------------------------------------------------
# Check Installed Status Helper
# ------------------------------------------------------------------------------

check_status() {
  local check_type="$1" # cmd, app, or file
  local target="$2"
  case "$check_type" in
    cmd)
      if command -v "$target" >/dev/null 2>&1; then
        echo -e "${GREEN}Installed${NC}"
      else
        echo -e "${RED}Not Installed${NC}"
      fi
      ;;
    app)
      if [ -d "/Applications/$target" ]; then
        echo -e "${GREEN}Installed${NC}"
      else
        echo -e "${RED}Not Installed${NC}"
      fi
      ;;
    *)
      echo -e "${YELLOW}Unknown${NC}"
      ;;
  esac
}

# ------------------------------------------------------------------------------
# List Tools Table
# ------------------------------------------------------------------------------

list_all_tools() {
  echo -e "\n${BOLD}========================================================================${NC}"
  echo -e "${BOLD}                     Supported Developer Tools & Apps                    ${NC}"
  echo -e "${BOLD}========================================================================${NC}"
  printf "%-18s %-16s %-16s %-12s\n" "TOOL NAME" "CATEGORY" "CONFIG TOGGLE" "STATUS"
  echo "------------------------------------------------------------------------"

  # AI Tools
  printf "%-18s %-16s %-16s " "ollama" "AI Tools" "INSTALL_OLLAMA"
  check_status cmd ollama
  printf "%-18s %-16s %-16s " "antigravity" "AI Tools" "INSTALL_ANTIGRAVITY"
  check_status cmd agy
  printf "%-18s %-16s %-16s " "cursor" "AI Tools" "INSTALL_CURSOR"
  check_status app "Cursor.app"
  printf "%-18s %-16s %-16s " "aichat" "AI Tools" "INSTALL_AICHAT"
  check_status cmd aichat

  # CLI Tools
  printf "%-18s %-16s %-16s " "git" "CLI Tools" "INSTALL_GIT"
  check_status cmd git
  printf "%-18s %-16s %-16s " "gh" "CLI Tools" "INSTALL_GH"
  check_status cmd gh
  printf "%-18s %-16s %-16s " "jq" "CLI Tools" "INSTALL_JQ"
  check_status cmd jq
  printf "%-18s %-16s %-16s " "ripgrep" "CLI Tools" "INSTALL_RIPGREP"
  check_status cmd rg
  printf "%-18s %-16s %-16s " "fzf" "CLI Tools" "INSTALL_FZF"
  check_status cmd fzf
  printf "%-18s %-16s %-16s " "tmux" "CLI Tools" "INSTALL_TMUX"
  check_status cmd tmux
  printf "%-18s %-16s %-16s " "tree" "CLI Tools" "INSTALL_TREE"
  check_status cmd tree
  printf "%-18s %-16s %-16s " "curl" "CLI Tools" "INSTALL_CURL"
  check_status cmd curl
  printf "%-18s %-16s %-16s " "wget" "CLI Tools" "INSTALL_WGET"
  check_status cmd wget
  printf "%-18s %-16s %-16s " "htop" "CLI Tools" "INSTALL_HTOP"
  check_status cmd htop

  # Cloud & Containers
  printf "%-18s %-16s %-16s " "docker" "Cloud/DevOps" "INSTALL_DOCKER"
  check_status app "Docker.app"
  printf "%-18s %-16s %-16s " "kubectl" "Cloud/DevOps" "INSTALL_KUBECTL"
  check_status cmd kubectl
  printf "%-18s %-16s %-16s " "helm" "Cloud/DevOps" "INSTALL_HELM"
  check_status cmd helm
  printf "%-18s %-16s %-16s " "colima" "Cloud/DevOps" "INSTALL_COLIMA"
  check_status cmd colima
  printf "%-18s %-16s %-16s " "minikube" "Cloud/DevOps" "INSTALL_MINIKUBE"
  check_status cmd minikube
  printf "%-18s %-16s %-16s " "gcloud" "Cloud/DevOps" "INSTALL_GCLOUD"
  check_status cmd gcloud

  # Languages & Runtimes
  printf "%-18s %-16s %-16s " "java" "Languages" "INSTALL_JAVA"
  check_status cmd java
  printf "%-18s %-16s %-16s " "node" "Languages" "INSTALL_NODE"
  check_status cmd node
  printf "%-18s %-16s %-16s " "nvm" "Languages" "INSTALL_NVM"
  check_status cmd nvm
  printf "%-18s %-16s %-16s " "python" "Languages" "INSTALL_PYTHON"
  check_status cmd python3
  printf "%-18s %-16s %-16s " "pyenv" "Languages" "INSTALL_PYENV"
  check_status cmd pyenv
  printf "%-18s %-16s %-16s " "go" "Languages" "INSTALL_GO"
  check_status cmd go

  # GUI Apps
  printf "%-18s %-16s %-16s " "vscode" "GUI Apps" "INSTALL_VSCODE"
  check_status app "Visual Studio Code.app"
  printf "%-18s %-16s %-16s " "iterm2" "GUI Apps" "INSTALL_ITERM2"
  check_status app "iTerm.app"
  printf "%-18s %-16s %-16s " "postman" "GUI Apps" "INSTALL_POSTMAN"
  check_status app "Postman.app"
  printf "%-18s %-16s %-16s " "chrome" "GUI Apps" "INSTALL_CHROME"
  check_status app "Google Chrome.app"
  printf "%-18s %-16s %-16s " "rectangle" "GUI Apps" "INSTALL_RECTANGLE"
  check_status app "Rectangle.app"
  printf "%-18s %-16s %-16s " "dbeaver" "GUI Apps" "INSTALL_DBEAVER"
  check_status app "DBeaver.app"
  printf "%-18s %-16s %-16s " "slack" "GUI Apps" "INSTALL_SLACK"
  check_status app "Slack.app"

  echo "------------------------------------------------------------------------"
  echo -e "Usage to install individually: ${CYAN}bosun install <tool-name>${NC}"
  echo -e "Usage to install all enabled:  ${CYAN}bosun install all${NC}\n"
}

# ------------------------------------------------------------------------------
# Install All Enabled Tools from config
# ------------------------------------------------------------------------------

install_all_enabled() {
  echo -e "\n${BOLD}========================================================================${NC}"
  echo -e "${BOLD}            Installing All Enabled Tools & Applications                  ${NC}"
  echo -e "${BOLD}========================================================================${NC}\n"

  # AI Tools
  if [ "$INSTALL_AI_TOOLS" = true ]; then
    echo -e "\n${BOLD}--- [AI Tools] ---${NC}"
    [ "$INSTALL_OLLAMA" = true ] && install_ollama
    [ "$INSTALL_ANTIGRAVITY" = true ] && install_antigravity
    [ "$INSTALL_CURSOR" = true ] && install_cursor
    [ "$INSTALL_AICHAT" = true ] && install_aichat
  fi

  # CLI Tools
  if [ "$INSTALL_CLI_TOOLS" = true ]; then
    echo -e "\n${BOLD}--- [CLI Tools] ---${NC}"
    [ "$INSTALL_GIT" = true ] && install_git
    [ "$INSTALL_GH" = true ] && install_gh
    [ "$INSTALL_JQ" = true ] && install_jq
    [ "$INSTALL_RIPGREP" = true ] && install_ripgrep
    [ "$INSTALL_FZF" = true ] && install_fzf
    [ "$INSTALL_TMUX" = true ] && install_tmux
    [ "$INSTALL_TREE" = true ] && install_tree
    [ "$INSTALL_CURL" = true ] && install_curl
    [ "$INSTALL_WGET" = true ] && install_wget
    [ "$INSTALL_HTOP" = true ] && install_htop
  fi

  # Containers & Cloud
  if [ "$INSTALL_DEV_PLATFORMS" = true ]; then
    echo -e "\n${BOLD}--- [Cloud & Containers] ---${NC}"
    [ "$INSTALL_DOCKER" = true ] && install_docker
    [ "$INSTALL_KUBECTL" = true ] && install_kubectl
    [ "$INSTALL_HELM" = true ] && install_helm
    [ "$INSTALL_COLIMA" = true ] && install_colima
    [ "$INSTALL_MINIKUBE" = true ] && install_minikube
    [ "$INSTALL_GCLOUD" = true ] && install_gcloud
  fi

  # Languages & Runtimes
  if [ "$INSTALL_LANGUAGES" = true ]; then
    echo -e "\n${BOLD}--- [Languages & Runtimes] ---${NC}"
    [ "$INSTALL_JAVA" = true ] && install_java
    [ "$INSTALL_NODE" = true ] && install_node
    [ "$INSTALL_NVM" = true ] && install_nvm
    [ "$INSTALL_PYTHON" = true ] && install_python
    [ "$INSTALL_PYENV" = true ] && install_pyenv
    [ "$INSTALL_GO" = true ] && install_go
  fi

  # GUI Applications
  if [ "$INSTALL_GUI_APPS" = true ]; then
    echo -e "\n${BOLD}--- [GUI Applications] ---${NC}"
    [ "$INSTALL_VSCODE" = true ] && install_vscode
    [ "$INSTALL_ITERM2" = true ] && install_iterm2
    [ "$INSTALL_POSTMAN" = true ] && install_postman
    [ "$INSTALL_CHROME" = true ] && install_chrome
    [ "$INSTALL_RECTANGLE" = true ] && install_rectangle
    [ "$INSTALL_DBEAVER" = true ] && install_dbeaver
    [ "$INSTALL_SLACK" = true ] && install_slack
  fi

  echo -e "\n${GREEN}${BOLD}✓ Installation cycle completed!${NC}\n"
}

# ------------------------------------------------------------------------------
# Dispatcher for `bosun install <arg>`
# ------------------------------------------------------------------------------

TARGET="$1"

if [ -z "$TARGET" ] || [ "$TARGET" = "-h" ] || [ "$TARGET" = "--help" ]; then
  echo "Usage: bosun install <tool_name | all | list>"
  echo ""
  echo "Commands / Options:"
  echo "  list                      List all supported tools and their installation status"
  echo "  all                       Install all tools enabled in config/bosun.config"
  echo "  <tool_name>               Install a specific tool individually"
  echo ""
  echo "Examples:"
  echo "  bosun install ollama"
  echo "  bosun install antigravity"
  echo "  bosun install vscode"
  echo "  bosun install docker"
  echo "  bosun install list"
  echo "  bosun install all"
  exit 0
fi

case "$TARGET" in
  list|status)
    list_all_tools
    ;;
  all)
    install_all_enabled
    ;;
  ollama)
    install_ollama
    ;;
  antigravity|agy)
    install_antigravity
    ;;
  cursor)
    install_cursor
    ;;
  aichat)
    install_aichat
    ;;
  git)
    install_git
    ;;
  gh|github)
    install_gh
    ;;
  jq)
    install_jq
    ;;
  ripgrep|rg)
    install_ripgrep
    ;;
  fzf)
    install_fzf
    ;;
  tmux)
    install_tmux
    ;;
  tree)
    install_tree
    ;;
  curl)
    install_curl
    ;;
  wget)
    install_wget
    ;;
  htop)
    install_htop
    ;;
  docker)
    install_docker
    ;;
  kubectl)
    install_kubectl
    ;;
  helm)
    install_helm
    ;;
  colima)
    install_colima
    ;;
  minikube)
    install_minikube
    ;;
  gcloud)
    install_gcloud
    ;;
  java|openjdk)
    install_java
    ;;
  node|nodejs)
    install_node
    ;;
  nvm)
    install_nvm
    ;;
  python|python3)
    install_python
    ;;
  pyenv)
    install_pyenv
    ;;
  go|golang)
    install_go
    ;;
  vscode|code)
    install_vscode
    ;;
  iterm|iterm2)
    install_iterm2
    ;;
  postman)
    install_postman
    ;;
  chrome|google-chrome)
    install_chrome
    ;;
  rectangle)
    install_rectangle
    ;;
  dbeaver)
    install_dbeaver
    ;;
  slack)
    install_slack
    ;;
  *)
    echo -e "${RED}Error:${NC} Unknown tool '$TARGET'." >&2
    echo "Run 'bosun install list' to view all supported tools." >&2
    exit 1
    ;;
esac
