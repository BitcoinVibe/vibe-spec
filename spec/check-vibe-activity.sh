#!/bin/bash
# Wrapper: point check-vibe-activity.pl at the Vibe GitHub token.
export VIBE_TOKEN_FILE="${VIBE_TOKEN_FILE:-$HOME/.config/knotsai/github-token-vibe}"
exec "$(dirname "$0")/check-vibe-activity.pl" "$@"
