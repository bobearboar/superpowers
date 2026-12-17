#!/usr/bin/env bash
# Bir ajan için ayrı git worktree ve branch açar.
# Kullanım: ./agent-worktree.sh <claude|codex> <konu>
# Örnek:    ./agent-worktree.sh codex login
#   -> ../<proje>-codex-login klasörü, codex/login branch'i
set -euo pipefail

AGENT="${1:-}"
TOPIC="${2:-}"

case "$AGENT" in
  claude|codex) ;;
  *) echo "Kullanım: $0 <claude|codex> <konu>" >&2; exit 1 ;;
esac
if [ -z "$TOPIC" ]; then
  echo "Kullanım: $0 <claude|codex> <konu>" >&2
  exit 1
fi

ROOT="$(git rev-parse --show-toplevel)"
NAME="$(basename "$ROOT")"
BRANCH="$AGENT/$TOPIC"
DIR="$(dirname "$ROOT")/$NAME-$AGENT-$TOPIC"

if [ -e "$DIR" ]; then
  echo "Hata: klasör zaten var: $DIR" >&2
  exit 1
fi

if git -C "$ROOT" show-ref --verify --quiet "refs/heads/$BRANCH"; then
  git -C "$ROOT" worktree add "$DIR" "$BRANCH"
else
  git -C "$ROOT" worktree add -b "$BRANCH" "$DIR"
fi

echo
echo "Hazır: $DIR ($BRANCH)"
echo "Ajanı bu klasörde başlat:  cd \"$DIR\" && $AGENT"
echo "İş bitince silmek için:     git worktree remove \"$DIR\""
