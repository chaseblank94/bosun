#!/bin/bash

# ==============================================================================
# Bosun - CLI Core Dispatcher
# Dispatches subcommands from any working directory with parameter forwarding.
# ==============================================================================

# Dynamically resolve root project directory
BOSUN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export BOSUN_DIR

# Load configuration if available
if [ -f "$BOSUN_DIR/config/bosun.config" ]; then
  source "$BOSUN_DIR/config/bosun.config"
fi

# Print version helper
show_version() {
  echo "Bosun ${VERSION:-v1.0}"
  exit 0
}

# Handle no arguments or global flags
if [ $# -eq 0 ]; then
  exec "$BOSUN_DIR/library/help.sh"
  exit 0
fi

case "$1" in
  -v|--version|version)
    show_version
    ;;
  -h|--help)
    exec "$BOSUN_DIR/library/help.sh"
    exit 0
    ;;
esac

COMMAND="$1"
shift

# Security: Prevent path traversal and arbitrary script execution outside library/
if [[ "$COMMAND" =~ [^a-zA-Z0-9_-] ]] || [ -z "$COMMAND" ]; then
  echo -e "\033[0;31mError:\033[0m Invalid command name '$COMMAND'." >&2
  echo -e "Run \033[0;36mbosun help\033[0m or \033[0;36mbosun list\033[0m to see all available commands." >&2
  exit 1
fi

TARGET_SCRIPT="$BOSUN_DIR/library/$COMMAND.sh"

if [ ! -f "$TARGET_SCRIPT" ]; then
  echo -e "\033[0;31mError:\033[0m Unknown bosun command '$COMMAND'." >&2
  echo -e "Run \033[0;36mbosun help\033[0m or \033[0;36mbosun list\033[0m to see all available commands." >&2
  exit 1
fi

# Execute the target command script forwarding all remaining arguments
exec "$TARGET_SCRIPT" "$@"
