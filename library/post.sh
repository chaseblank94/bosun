#!/bin/bash

# ==============================================================================
# Bosun Post Command
# HTTP POST utility for JSON payloads with formatted output.
# ==============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

URL="$1"
PAYLOAD="$2"
shift 2 2>/dev/null || true

if [ -z "$URL" ] || [ -z "$PAYLOAD" ] || [ "$URL" = "-h" ] || [ "$URL" = "--help" ]; then
  echo "Usage: bosun post <URL> <JSON_BODY | @FILE_PATH> [curl options...]"
  echo ""
  echo "Sends an HTTP POST request with application/json content type."
  echo ""
  echo "Examples:"
  echo "  bosun post https://httpbin.org/post '{\"name\": \"Alice\", \"role\": \"developer\"}'"
  echo "  bosun post https://api.example.com/items @payload.json"
  echo "  bosun post https://api.example.com/login '{\"user\":\"admin\"}' -H 'X-Custom-Header: value'"
  exit 0
fi

BODY_FILE=$(mktemp)

# Handle file vs inline string
if [[ "$PAYLOAD" =~ ^@ ]]; then
  HTTP_CODE=$(curl -s -w "%{http_code}" -o "$BODY_FILE" -X POST "$URL" \
    -H "Content-Type: application/json" \
    --data-binary "$PAYLOAD" "$@")
else
  HTTP_CODE=$(curl -s -w "%{http_code}" -o "$BODY_FILE" -X POST "$URL" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD" "$@")
fi

echo -e "${BLUE}[HTTP POST]${NC} $URL"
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
