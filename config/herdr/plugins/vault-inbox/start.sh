#!/usr/bin/env bash
set -euo pipefail

NAME=vault-inbox
VAULT=/home/m/obsidian
ROLE=/home/m/projects/nixfiles/config/claude/vault-inbox.md
DEFAULT_SOCKET=/home/m/.config/herdr/herdr.sock
herdr=$HERDR_BIN_PATH

[ "$HERDR_SOCKET_PATH" = "$DEFAULT_SOCKET" ] || exit 0

previous=$("$herdr" workspace list | jq -r '.result.workspaces[] | select(.label | test("(^|\\] )inbox$")) | .workspace_id')
pane=$("$herdr" workspace create --cwd "$VAULT" --label inbox --no-focus | jq -r '.result.root_pane.pane_id')
for workspace in $previous; do "$herdr" workspace close "$workspace" >/dev/null; done
"$herdr" agent start "$NAME" --kind claude --pane "$pane" -- -n "$NAME" --strict-mcp-config --append-system-prompt-file "$ROLE"
