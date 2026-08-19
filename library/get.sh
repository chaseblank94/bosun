#!/bin/bash

# ==============================================================================
# Bosun Get Command
# HTTP GET request utility with formatted JSON response.
# ==============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

URL="$1"
shift 2>/dev/null || true

if [ -z "$URL" ] || [ "$URL" = "-h" ] || [ "$URL" = "--help" ]; then
  echo "Usage: bosun get <URL> [curl options...]"
  echo ""
  echo "Sends an HTTP GET request and pretty-prints JSON responses if jq is available."
  echo ""
  echo "Examples:"
  echo "  bosun get https://httpbin.org/get"
  echo "  bosun get https://api.github.com/zen"
  echo "  bosun get https://api.example.com/v1/users -H 'Authorization: Bearer token123'"
  exit 0
fi

# Temp file for body and headers
BODY_FILE=$(mktemp)
HTTP_CODE=$(curl -s -w "%{http_code}" -o "$BODY_FILE" -X GET "$URL" "$@")

echo -e "${BLUE}[HTTP GET]${NC} $URL"
if [[ "$HTTP_CODE" =~ ^2 ]]; then
  echo -e "${GREEN}[STATUS]${NC} HTTP $HTTP_CODE"
else
  echo -e "${RED}[STATUS]${NC} HTTP $HTTP_CODE"
fi
echo "------------------------------------------------------------------------"

if command -v jq >/dev/null 2>&1 && jq . "$BODY_FILE" >/dev/null 2>&1; then
  jq . "$BODY_FILE"
else
  cat "$BODY_FILE"
  echo ""
fi

rm -f "$BODY_FILE"
