#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
MODE="--full"; HARDWARE=0
for arg in "$@"; do
 case "$arg" in
  --full|--configs-only|--packages-only) MODE="$arg" ;;
  --include-hardware) HARDWARE=1 ;;
  --help|-h) echo "Uso: ./install.sh [--full|--configs-only|--packages-only] [--include-hardware]"; exit 0 ;;
  *) echo "Opção desconhecida: $arg" >&2; exit 2 ;;
 esac
done
fail(){ echo "[ERRO] $*" >&2; exit 1; }
[[ "$EUID" -ne 0 ]] || fail "Execute como usuário normal, sem sudo."
[[ -r /etc/arch-release ]] || fail "Requer Arch Linux ou derivado."
command -v pacman >/dev/null || fail "pacman não encontrado."
command -v python3 >/dev/null || fail "Python 3 não encontrado."
if [[ "$MODE" != "--configs-only" && ! -f "$ROOT/system/source-profile.txt" ]]; then
 fail "Snapshot da máquina principal ausente. Rode tools/sync-current-arch.sh no PC principal e envie ao GitHub."
fi
manifest(){ [[ ! -f "$1" ]] || grep -Ev '^[[:space:]]*(#|$)' "$1"; }
install_packages(){
 local pkgs
 if [[ "$HARDWARE" == 1 ]]; then
  cat "$ROOT/pacotes-arch.txt" "$ROOT/packages/hardware-arch.txt" 2>/dev/null | grep -Ev '^[[:space:]]*(#|$)' | sort -u > /tmp/dotfiles-native.$$
 else manifest "$ROOT/pacotes-arch.txt" | sort -u > /tmp/dotfiles-native.$$
 fi
 if [[ "$HARDWARE" == 1 ]]; then
  cat "$ROOT/pacotes-aur.txt" "$ROOT/packages/hardware-aur.txt" 2>/dev/null | grep -Ev '^[[:space:]]*(#|$)' | sort -u > /tmp/dotfiles-aur.$$
 else manifest "$ROOT/pacotes-aur.txt" | sort -u > /tmp/dotfiles-aur.$$
 fi
 pkgs="$(wc -l < /tmp/dotfiles-native.$$)"
 if (( pkgs > 0 )); then xargs -r sudo pacman -Syu --needed --noconfirm < /tmp/dotfiles-native.$$
 else sudo pacman -Syu --needed --noconfirm; fi
 if [[ -s /tmp/dotfiles-aur.$$ ]]; then
  if ! command -v yay >/dev/null && ! command -v paru >/dev/null; then
   sudo pacman -S --needed --noconfirm git base-devel
   tmp="$(mktemp -d)"; git clone https://aur.archlinux.org/yay.git "$tmp/yay"
   (cd "$tmp/yay" && makepkg -si --noconfirm); rm -rf "$tmp"
  fi
  if command -v yay >/dev/null; then xargs -r yay -S --needed --noconfirm < /tmp/dotfiles-aur.$$
  else xargs -r paru -S --needed --noconfirm < /tmp/dotfiles-aur.$$; fi
 fi
 rm -f /tmp/dotfiles-native.$$ /tmp/dotfiles-aur.$$
 if command -v flatpak >/dev/null && [[ -s "$ROOT/packages/flatpak.txt" ]]; then
  flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  while IFS= read -r app; do [[ -z "$app" || "$app" == \#* ]] || flatpak install --user --noninteractive flathub "$app"; done < "$ROOT/packages/flatpak.txt"
 fi
 editor=""; command -v code >/dev/null && editor=code; [[ -n "$editor" ]] || { command -v code-oss >/dev/null && editor=code-oss; }
 if [[ -n "$editor" && -f "$ROOT/vscode-extensions.txt" ]]; then
  while IFS= read -r ext; do [[ -z "$ext" || "$ext" == \#* ]] || "$editor" --install-extension "$ext" || true; done < "$ROOT/vscode-extensions.txt"
 fi
}
BACKUP="$HOME/.local/state/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
backup(){ local path="$1" rel="$2"; [[ ! -e "$path" ]] && return 0; mkdir -p "$BACKUP/$(dirname "$rel")"; cp -a "$path" "$BACKUP/$rel"; }
apply_configs(){
 mkdir -p "$HOME/.config" "$HOME/.local/share"
 for src in "$ROOT"/config/*; do
  [[ -d "$src" ]] || continue
  name="$(basename "$src")"; [[ "$name" == quickshell ]] && continue
  dest="$HOME/.config/$name"; backup "$dest" ".config/$name"; rm -rf -- "$dest"; mkdir -p "$dest"
  if [[ "$name" == caelestia ]]; then
   for item in "$src"/*; do
    [[ ! -e "$item" ]] && continue
    [[ "$(basename "$item")" == utils ]] && continue
    cp -a "$item" "$dest/"
   done
  else cp -a "$src/." "$dest/"; fi
 done
 if [[ -f "$ROOT/config/starship.toml" ]]; then backup "$HOME/.config/starship.toml" ".config/starship.toml"; cp -f "$ROOT/config/starship.toml" "$HOME/.config/starship.toml"; fi
 for rel in .local/share/icons .local/share/fonts .themes .icons; do
  src="$ROOT/$rel"; dest="$HOME/$rel"
  [[ ! -d "$src" ]] && continue
  backup "$dest" "$rel"
  mkdir -p "$dest"; cp -a "$src/." "$dest/"
 done
 if [[ -d "$ROOT/wallpapers/static" ]]; then mkdir -p "$HOME/Pictures/Wallpapers/Dotfiles"; cp -an "$ROOT/wallpapers/static/." "$HOME/Pictures/Wallpapers/Dotfiles/"; fi
 python3 - "$HOME/.config" "$HOME" <<'PY'
import sys
from pathlib import Path
root,home=Path(sys.argv[1]),sys.argv[2]
ext={".fish",".conf",".lua",".json",".jsonc",".qml",".py",".sh",".txt",".toml",".ini",".css",".yaml",".yml"}
for p in root.rglob("*"):
 if not p.is_file() or p.suffix.lower() not in ext: continue
 try: old=p.read_text(encoding="utf-8")
 except (UnicodeDecodeError,OSError): continue
 new=old.replace("__HOME__",home)
 if new!=old: p.write_text(new,encoding="utf-8")
PY
 # Customizações Python do Caelestia: só instalar quando a versão do shell coincide com a origem.
 if [[ -d "$ROOT/config/caelestia/utils" && -f "$ROOT/system/source-profile.txt" ]]; then
  expected_shell="$(awk -F= '$1=="caelestia_shell_package"{print $2}' "$ROOT/system/source-profile.txt")"
  expected_cli="$(awk -F= '$1=="caelestia_cli_package"{print $2}' "$ROOT/system/source-profile.txt")"
  current_shell="$(pacman -Q caelestia-shell 2>/dev/null | awk '{print $2}' || true)"
  current_cli="$(pacman -Q caelestia-cli 2>/dev/null | awk '{print $2}' || true)"
  if [[ -n "$expected_shell" && "$current_shell" == "$expected_shell" && -n "$expected_cli" && "$current_cli" == "$expected_cli" ]]; then
   utils_path="$(python3 - <<'PY'
import importlib.util
spec=importlib.util.find_spec("caelestia.utils")
if spec and spec.submodule_search_locations:
 print(next(iter(spec.submodule_search_locations)))
PY
)"
   if [[ -n "$utils_path" && -d "$utils_path" ]]; then
    backup "$utils_path" "system/caelestia-utils"
    sudo rm -rf "$utils_path"
    sudo cp -a "$ROOT/config/caelestia/utils" "$utils_path"
    echo "[OK] Utilitários Caelestia aplicados com versão compatível."
   fi
  else
   echo "[INFO] Utilitários Python Caelestia ignorados: versões do Shell/CLI diferentes da origem."
  fi
 fi
 if [[ -d "$ROOT/config/quickshell/overrides" && -f "$ROOT/system/source-profile.txt" ]]; then
  expqs="$(awk -F= '$1=="quickshell_package"{print $2}' "$ROOT/system/source-profile.txt")"
  expshell="$(awk -F= '$1=="caelestia_shell_package"{print $2}' "$ROOT/system/source-profile.txt")"
  curqs="$(pacman -Q quickshell-git 2>/dev/null | awk '{print $2}' || pacman -Q quickshell 2>/dev/null | awk '{print $2}' || true)"
  curshell="$(pacman -Q caelestia-shell 2>/dev/null | awk '{print $2}' || true)"
  if [[ -n "$expqs" && "$curqs" == "$expqs" && -n "$expshell" && "$curshell" == "$expshell" ]]; then
   while IFS= read -r -d '' file; do
    rel="$(realpath --relative-to="$ROOT/config/quickshell/overrides" "$file")"
    target="$HOME/.config/quickshell/caelestia/$rel"; backup "$target" "quickshell/caelestia/$rel"
    mkdir -p "$(dirname "$target")"; cp -a "$file" "$target"
   done < <(find "$ROOT/config/quickshell/overrides" -type f -print0)
  else echo "[INFO] Overrides QML ignorados: versão do Caelestia/Quickshell diferente da origem."; fi
 fi
 command -v fc-cache >/dev/null && fc-cache -f >/dev/null 2>&1 || true
 echo "[OK] Configurações aplicadas. Backups em $BACKUP"
}
case "$MODE" in
 --full) install_packages; apply_configs ;;
 --configs-only) apply_configs ;;
 --packages-only) install_packages ;;
esac
echo "[OK] Concluído. Wallpapers em ~/Pictures/Wallpapers/Dotfiles."
echo "Defina um wallpaper: caelestia wallpaper -f CAMINHO_DA_IMAGEM"
echo "Cores dinâmicas: caelestia scheme set -n dynamic"
echo "Kernel/CachyOS, firmware, bootloader, repositórios e firewall não foram alterados automaticamente."
