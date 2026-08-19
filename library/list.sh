#!/bin/bash

# ==============================================================================
# Bosun List Command
# Displays a structured, formatted list of all available commands.
# ==============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "\n${BOLD}========================================================================${NC}"
echo -e "${BOLD}                       Available Bosun Commands                          ${NC}"
echo -e "${BOLD}========================================================================${NC}\n"

echo -e "${YELLOW}Core & Management:${NC}"
printf "  ${CYAN}%-16s${NC} %s\n" "help" "Display comprehensive CLI help and manual"
printf "  ${CYAN}%-16s${NC} %s\n" "list" "List all available bosun commands and descriptions"
printf "  ${CYAN}%-16s${NC} %s\n" "update" "Pull latest bosun repository updates from git"
printf "  ${CYAN}%-16s${NC} %s\n" "upgrade" "Upgrade installed packages, homebrew casks, and tools"
printf "  ${CYAN}%-16s${NC} %s\n" "uninstall" "Safely remove bosun alias and clean up setup"

echo -e "\n${YELLOW}Developer Tools & Packages:${NC}"
printf "  ${CYAN}%-16s${NC} %s\n" "install" "Install individual developer tools/apps or bulk install (e.g. install ollama)"
printf "  ${CYAN}%-16s${NC} %s\n" "load" "Clone project repositories using configured host or git URL"

echo -e "\n${YELLOW}API & Networking Utilities:${NC}"
printf "  ${CYAN}%-16s${NC} %s\n" "get" "Send HTTP GET request with formatted JSON output"
printf "  ${CYAN}%-16s${NC} %s\n" "post" "Send HTTP POST request with JSON payload"

echo -e "\n${YELLOW}Cloud & Infrastructure:${NC}"
printf "  ${CYAN}%-16s${NC} %s\n" "gcp-deploy" "Deploy / update container image tag to GKE deployment"

echo -e "\n------------------------------------------------------------------------"
echo -e "Run ${CYAN}bosun <command> --help${NC} for detailed usage on any command.\n"