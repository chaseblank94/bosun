#!/bin/bash

# ==============================================================================
# Bosun GCP Deploy Command
# Updates container image tag on a GKE deployment and monitors rollout.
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

DEPLOYMENT="$1"
IMAGE_TAG="$2"
CONTAINER="${3:-$DEPLOYMENT}"
NAMESPACE="${4:-default}"

if [ -z "$DEPLOYMENT" ] || [ -z "$IMAGE_TAG" ] || [ "$DEPLOYMENT" = "-h" ] || [ "$DEPLOYMENT" = "--help" ]; then
  echo "Usage: bosun gcp-deploy <deployment-name> <image-tag> [container-name] [namespace]"
  echo ""
  echo "Updates the container image on a Kubernetes (GKE) deployment and tracks the rollout."
  echo ""
  echo "Arguments:"
  echo "  <deployment-name>   Name of the Kubernetes deployment (e.g. auth-service)"
  echo "  <image-tag>         Full image URL or tag (e.g. gcr.io/my-project/auth-service:v2.1.0)"
  echo "  [container-name]    Container name inside pod (defaults to deployment name)"
  echo "  [namespace]         Kubernetes namespace (defaults to 'default')"
  echo ""
  echo "Examples:"
  echo "  bosun gcp-deploy api-server gcr.io/my-org/api-server:v1.2.3"
  echo "  bosun gcp-deploy worker gcr.io/my-org/worker:v1.2.3 worker-pod prod"
  exit 0
fi

if ! command -v kubectl >/dev/null 2>&1; then
  echo -e "${RED}[ERROR]${NC} kubectl is not installed. Run 'bosun install kubectl' first." >&2
  exit 1
fi

CURRENT_CONTEXT=$(kubectl config current-context 2>/dev/null || echo "Unknown")
echo -e "${BLUE}[INFO]${NC} Current Kubernetes Context: ${CYAN}${CURRENT_CONTEXT}${NC}"
echo -e "${BLUE}[INFO]${NC} Target Deployment: ${CYAN}${DEPLOYMENT}${NC} (Namespace: ${NAMESPACE})"
echo -e "${BLUE}[INFO]${NC} Setting container '${CYAN}${CONTAINER}${NC}' image to: ${YELLOW}${IMAGE_TAG}${NC}"

read -p "Proceed with deployment? [y/N]: " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
  echo -e "${YELLOW}Deployment cancelled by user.${NC}"
  exit 0
fi

echo -e "\n${BLUE}--> Updating image...${NC}"
kubectl set image "deployment/${DEPLOYMENT}" "${CONTAINER}=${IMAGE_TAG}" -n "$NAMESPACE"

echo -e "${BLUE}--> Monitoring rollout status...${NC}"
kubectl rollout status "deployment/${DEPLOYMENT}" -n "$NAMESPACE"

if [ $? -eq 0 ]; then
  echo -e "\n${GREEN}${BOLD}✓ Deployment successfully rolled out!${NC}\n"
else
  echo -e "\n${RED}[ERROR]${NC} Rollout failed or timed out." >&2
  exit 1
fi
