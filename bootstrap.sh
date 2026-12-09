#!/usr/bin/env bash
set -Eeuo pipefail
REPO="https://github.com/LourenzoARC/dotfiles.git"
DIR="$HOME/dotfiles"
[[ -r /etc/arch-release ]] || { echo "[ERRO] Requer Arch Linux ou derivado." >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "[ERRO] Instale git: sudo pacman -S git" >&2; exit 1; }
if [[ -d "$DIR/.git" ]]; then
 [[ -z "$(git -C "$DIR" status --porcelain)" ]] || { echo "[ERRO] ~/dotfiles tem mudanças locais. Faça commit/stash antes." >&2; exit 1; }
 git -C "$DIR" pull --ff-only origin main
else
 [[ ! -e "$DIR" ]] || { echo "[ERRO] ~/dotfiles existe e não é clone Git." >&2; exit 1; }
 git clone --branch main "$REPO" "$DIR"
fi
exec bash "$DIR/install.sh" --full
