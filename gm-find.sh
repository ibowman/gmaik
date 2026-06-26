#!/usr/bin/env bash
set -euo pipefail

if ! command -v notmuch > /dev/null 2>&1; then
    echo "Error: notmuch not found — install it with: sudo apt install notmuch" >&2
    exit 1
fi
if ! notmuch count > /dev/null 2>&1; then
    db_path="$(notmuch config get database.path 2>/dev/null || true)"
    if [ -n "$db_path" ] && [ ! -d "$db_path" ]; then
        echo "Error: email storage at '$db_path' does not exist — is the drive mounted?" >&2
    else
        echo "Error: notmuch database is not accessible." >&2
        echo "Run ./init.sh to initialise the database, or check your notmuch configuration." >&2
    fi
    exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
finder="$script_dir/_find-mails.py"

if [ ! -f "$finder" ]; then
    echo "Error: Helper script '_find-mails.py' not found in $script_dir"
    exit 1
fi

# If no arguments provided, default to "Primary" view
if [ $# -eq 0 ]; then
    # We use **/.../** wildcards to match these folders regardless of 
    # where mbsync put them (e.g. inside [Gmail] or at the root).
    query="tag:inbox \
    and not path:\"**/Promotions/**\" \
    and not path:\"**/Social/**\" \
    and not path:\"**/Updates/**\" \
    and not path:\"**/Forums/**\""
    
    python3 "$finder" "$query"
else
    # Pass user arguments directly
    python3 "$finder" "$@"
fi