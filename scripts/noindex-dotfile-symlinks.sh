#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf '%s\n' \
    "Usage: ./scripts/kimi-symlinks.sh [path ...]" \
    "" \
    "Moves target directories to <path>.noindex and creates a symlink at <path>" \
    "so macOS Spotlight skips indexing them while preserving the original path." \
    "" \
    "With no arguments, processes the default Kimi and agent/cache directories" \
    "under \"\$HOME\"."
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

if [ "$#" -gt 0 ]; then
  dirs=("$@")
else
  dirs=(
    "$HOME/.kimi-code"
    "$HOME/.kimi-cu"
    "$HOME/.kimi-webbridge"
    "$HOME/.kimi-work"
    "$HOME/.agents"
    "$HOME/.cagent"
    "$HOME/.copilot"
    "$HOME/.gemini"
    "$HOME/.genkit"
    "$HOME/.github-copilot-cli"
    "$HOME/.gnostr-mcp-agent"
    "$HOME/.opencode"
    "$HOME/.qvac"
    "$HOME/.cache"
    "$HOME/.cargo"
    "$HOME/.cocoapods"
    "$HOME/.docker"
    "$HOME/.elan"
    "$HOME/.electron-gyp"
    "$HOME/.gem"
    "$HOME/.ipfs"
    "$HOME/.jsipfs"
    "$HOME/.mint"
    "$HOME/.npm"
    "$HOME/.nvm"
    "$HOME/.radicle"
    "$HOME/.rustup"
    "$HOME/.swiftpm"
    "$HOME/.wasi-sdk"
    "$HOME/.wasmtime"
  )
fi

for dir in "${dirs[@]}"; do
  dir="${dir%/}"
  noindex="${dir}.noindex"

  if [ -L "$dir" ]; then
    target="$(readlink "$dir")"
    echo "Already symlinked: $dir -> $target"
    continue
  fi

  if [ -d "$dir" ]; then
    if command -v lsof >/dev/null 2>&1 && lsof +D "$dir" >/dev/null 2>&1; then
      echo "Warning: open files detected inside $dir" >&2
    fi
    mv "$dir" "$noindex"
    ln -s "$noindex" "$dir"
    echo "Moved and linked: $dir -> $noindex"
  elif [ -e "$dir" ]; then
    echo "Skipping non-directory path: $dir" >&2
  else
    mkdir -p "$noindex"
    ln -s "$noindex" "$dir"
    echo "Created and linked: $dir -> $noindex"
  fi
done

for d in "$HOME"/.*.noindex; do
  [ -d "$d" ] || continue
  count=$(mdfind -onlyin "$d" 'kMDItemFSName == "*"' 2>/dev/null | wc -l | tr -d ' ')
  printf '%s indexed: %s\n' "$count" "$d"
done
