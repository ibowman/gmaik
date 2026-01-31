#!/usr/bin/env bash
set -euo pipefail

mbsync gmail
notmuch new 2>&1 | grep --line-buffered -v "Ignoring non-mail file"
echo "Find, browse emails with ./gm-find.sh <search text>." 