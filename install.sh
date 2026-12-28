#!/bin/sh
# Install the seven swarm skills into Hermes.
# Usage: ./install.sh [profile]
# With no argument, installs into the default profile (~/.hermes).
set -eu

SRC="$(cd "$(dirname "$0")" && pwd)/skills/swarm"
ROOT="${HERMES_HOME:-$HOME/.hermes}"

if [ "$#" -ge 1 ]; then
  ROOT="$ROOT/profiles/$1"
fi

if [ ! -f "$ROOT/config.yaml" ] && [ "$#" -ge 1 ]; then
  echo "No Hermes profile at $ROOT" >&2
  exit 1
fi

DEST="$ROOT/skills/swarm"
mkdir -p "$DEST"
cp -R "$SRC"/. "$DEST"/

echo "Installed 7 skills into $DEST"
echo "They apply from the next session; load one with: hermes skills list | grep -i swarm"
