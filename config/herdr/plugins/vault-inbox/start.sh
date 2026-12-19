#!/usr/bin/env bash
set -euo pipefail

NAME=vault-inbox
VAULT=/home/m/obsidian
ROLE=/home/m/projects/nixfiles/config/claude/vault-inbox.md
DEFAULT_SOCKET=/home/m/.config/herdr/herdr.sock
herdr=$HERDR_BIN_PATH

[ "$HERDR_SOCKET_PATH" = "$DEFAULT_SOCKET" ] || exit 0
! "$herdr" agent get "$NAME" >/dev/null 2>&1 || exit 0

pane=$("$herdr" workspace create --cwd "$VAULT" --label inbox --no-focus | jq -r '.result.root_pane.pane_id')
"$herdr" agent start "$NAME" --kind claude --pane "$pane" -- -n "$NAME" --append-system-prompt-file "$ROLE"
