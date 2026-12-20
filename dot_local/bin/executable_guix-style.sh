#!/bin/bash
# Usage: guix-style <package-name> [-L <channel-path>]
#
# Runs all guix style rules in the recommended order, then lints.
set -euo pipefail

CHANNEL_PATH="$HOME/Projects/guix-channel/"

if [ $# -lt 1 ]; then
    echo
    echo "Usage: guix-style <package-name> [-L <channel-path>]"
    echo
    echo "Example: guix-style cp2k"
    echo "         guix-style cp2k -L /other/channel/"
    echo
    echo "Default channel: $CHANNEL_PATH"
    echo
    exit 1
fi

PKG="$1"
shift

# Use provided -L or fall back to default
if [ $# -gt 0 ]; then
    EXTRA_ARGS=("$@")
else
    EXTRA_ARGS=(-L "$CHANNEL_PATH")
fi

echo "==> Styling arguments..."
guix style -S arguments "${EXTRA_ARGS[@]}" "$PKG"

echo "==> Styling inputs..."
guix style -S inputs "${EXTRA_ARGS[@]}" "$PKG"

echo "==> Styling git-source..."
guix style -S git-source "${EXTRA_ARGS[@]}" "$PKG"

echo "==> Styling format..."
guix style -S format "${EXTRA_ARGS[@]}" "$PKG"

echo "==> Linting..."
guix lint "${EXTRA_ARGS[@]}" "$PKG"

echo "==> Done."
