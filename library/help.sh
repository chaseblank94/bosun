#!/bin/bash

# ==============================================================================
# Bosun Help Command
# Displays CLI manual, syntax, examples, and options.
# ==============================================================================

CYAN='\033[0;36m'
BOLD='\033[1m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BOLD}⚓ Bosun${NC} - Developer workstation outfitting and workflow automation.

${BOLD}USAGE:${NC}
  ${CYAN}bosun <COMMAND> [OPTIONS] [ARGUMENTS]${NC}

${BOLD}COMMANDS:${NC}
  ${YELLOW}Core & Management:${NC}
    ${CYAN}help${NC}                          Display this help manual
    ${CYAN}list${NC}                          Display categorized list of available commands
    ${CYAN}update${NC}                        Pull the latest Bosun scripts and updates
    ${CYAN}upgrade${NC}                       Upgrade system tools, homebrew formulas, and apps
    ${CYAN}uninstall${NC}                     Remove bosun alias and clean up

  ${YELLOW}Tool & App Management:${NC}
    ${CYAN}install <tool | all | list>${NC}   Install individual dev tools/apps (e.g. ollama, antigravity, vscode)
    ${CYAN}load <repo-name | url>${NC}        Clone a git repository (from GitLab/GitHub or custom URL)

  ${YELLOW}Developer Utilities:${NC}
    ${CYAN}get <URL> [flags]${NC}             Send an HTTP GET request with formatted JSON output
    ${CYAN}post <URL> <DATA> [flags]${NC}     Send an HTTP POST request with JSON payload
    ${CYAN}gcp-deploy <app> <tag>${NC}        Deploy container tag to GKE Kubernetes cluster

${BOLD}GLOBAL OPTIONS:${NC}
  -v, --version, version         Print Bosun version
  -h, --help                     Print this help manual

${BOLD}EXAMPLES:${NC}
  # List all available commands
  bosun list

  # Check installation status of supported developer tools
  bosun install list

  # Install specific tools individually
  bosun install ollama
  bosun install antigravity
  bosun install vscode
  bosun install docker

  # Clone a project repo
  bosun load my-org/service-backend

  # Test an API endpoint
  bosun get https://httpbin.org/get
  bosun post https://httpbin.org/post '{"message": "hello world"}'

  # Update bosun to latest version
  bosun update

${BOLD}MORE INFO:${NC}
  Run '${CYAN}bosun <COMMAND> --help${NC}' for detailed help on a specific command.
"