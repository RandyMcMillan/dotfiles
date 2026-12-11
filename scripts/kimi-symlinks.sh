#!/usr/bin/env bash
set -euo pipefail

dirs=(
  "$HOME/.kimi-code"
  "$HOME/.kimi-cu"
  "$HOME/.kimi-webbridge"
  "$HOME/.kimi-work"
)

for dir in "${dirs[@]}"; do
  noindex="${dir}.noindex"

  if [ -L "$dir" ]; then
    target="$(readlink "$dir")"
    echo "Already symlinked: $dir -> $target"
    continue
  fi

  if [ -d "$dir" ]; then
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
