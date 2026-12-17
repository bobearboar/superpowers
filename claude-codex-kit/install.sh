#!/usr/bin/env bash
# Claude Code + Codex ortak çalışma kitini bir projeye kurar.
# Kullanım: ./install.sh /proje/yolu
# Var olan dosyaların üzerine yazmaz.
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-}"

if [ -z "$TARGET" ]; then
  echo "Kullanım: $0 /proje/yolu" >&2
  exit 1
fi
if [ ! -d "$TARGET" ]; then
  echo "Hata: klasör yok: $TARGET" >&2
  exit 1
fi
TARGET="$(cd "$TARGET" && pwd)"

copy_if_missing() {
  local rel="$1"
  local src="$KIT_DIR/templates/$rel"
  local dst="$TARGET/$rel"
  if [ -e "$dst" ]; then
    echo "atlandı (zaten var): $rel"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    echo "eklendi: $rel"
  fi
}

copy_if_missing "AGENTS.md"
copy_if_missing "docs/handoff/HANDOFF.md"
mkdir -p "$TARGET/docs/superpowers/plans" "$TARGET/docs/superpowers/specs"

# CLAUDE.md: yoksa oluştur, varsa ve AGENTS.md'yi içe aktarmıyorsa başa ekle.
if [ ! -e "$TARGET/CLAUDE.md" ]; then
  cp "$KIT_DIR/templates/CLAUDE.md" "$TARGET/CLAUDE.md"
  echo "eklendi: CLAUDE.md"
elif ! grep -q '^@AGENTS.md' "$TARGET/CLAUDE.md"; then
  tmp="$(mktemp)"
  { echo "@AGENTS.md"; echo; cat "$TARGET/CLAUDE.md"; } > "$tmp"
  mv "$tmp" "$TARGET/CLAUDE.md"
  echo "güncellendi: CLAUDE.md (başına @AGENTS.md eklendi)"
else
  echo "atlandı (zaten @AGENTS.md içeriyor): CLAUDE.md"
fi

if [ -e "$TARGET/agent-worktree.sh" ]; then
  echo "atlandı (zaten var): agent-worktree.sh"
else
  cp "$KIT_DIR/agent-worktree.sh" "$TARGET/agent-worktree.sh"
  chmod +x "$TARGET/agent-worktree.sh"
  echo "eklendi: agent-worktree.sh"
fi

# Worktree klasörleri projenin dışında açılır; .gitignore gerekmez.
echo
echo "Kurulum tamam. Sıradaki adım: $TARGET/AGENTS.md içindeki TODO satırlarını doldur."
