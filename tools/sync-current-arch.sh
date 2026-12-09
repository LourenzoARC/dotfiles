#!/usr/bin/env bash
set -Eeuo pipefail
REPO="https://github.com/LourenzoARC/dotfiles.git"
DIR="$HOME/dotfiles"
fail(){ echo "[ERRO] $*" >&2; exit 1; }
[[ -r /etc/arch-release ]] || fail "Use em Arch Linux ou derivado."
command -v git >/dev/null || fail "Instale git: sudo pacman -S git"
command -v pacman >/dev/null || fail "pacman não encontrado."
if [[ -d "$DIR/.git" ]]; then
  [[ "$(git -C "$DIR" remote get-url origin)" == *"LourenzoARC/dotfiles"* ]] || fail "~/dotfiles não é o repositório esperado."
  [[ -z "$(git -C "$DIR" status --porcelain)" ]] || fail "Há alterações locais em ~/dotfiles. Faça commit/stash antes."
  git -C "$DIR" pull --ff-only origin main
else
  [[ ! -e "$DIR" ]] || fail "~/dotfiles existe e não é clone Git."
  git clone --branch main "$REPO" "$DIR"
fi
copy_tree(){
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0
  mkdir -p "$(dirname "$dst")"
  rm -rf -- "$dst"
  mkdir -p "$dst"
  cp -a "$src/." "$dst/"
  echo "[OK] Capturado: $src"
}
for name in hypr fish kitty fastfetch btop waybar rofi nvim gtk-3.0 gtk-4.0 qt5ct qt6ct Kvantum; do
  copy_tree "$HOME/.config/$name" "$DIR/config/$name"
done
[[ ! -f "$HOME/.config/starship.toml" ]] || cp -f "$HOME/.config/starship.toml" "$DIR/config/starship.toml"
mkdir -p "$DIR/config/caelestia"
for name in shell.json hypr-user.lua hypr-vars.lua user-config.fish; do
  [[ ! -f "$HOME/.config/caelestia/$name" ]] || cp -f "$HOME/.config/caelestia/$name" "$DIR/config/caelestia/$name"
done
UTILS_PATH="$(python3 - <<'PY'
import importlib.util
spec=importlib.util.find_spec("caelestia.utils")
if spec and spec.submodule_search_locations:
 print(next(iter(spec.submodule_search_locations)))
PY
)"
if [[ -n "$UTILS_PATH" && -d "$UTILS_PATH" ]]; then
  copy_tree "$UTILS_PATH" "$DIR/config/caelestia/utils"
fi
if [[ -f "$DIR/config/caelestia/shell.json" ]]; then
python3 - "$DIR/config/caelestia/shell.json" "$DIR/config/caelestia/assets" <<'PY'
import hashlib,json,shutil,sys
from pathlib import Path
cfg,assets=Path(sys.argv[1]),Path(sys.argv[2])
try: data=json.loads(cfg.read_text(encoding="utf-8"))
except Exception as e: raise SystemExit(f"shell.json inválido; exportação cancelada: {e}")
assets.mkdir(parents=True,exist_ok=True)
refs=[]
general=data.get("general",{})
if isinstance(general,dict) and isinstance(general.get("logo"),str): refs.append((general,"logo"))
paths=data.get("paths",{})
if isinstance(paths,dict): refs.extend((paths,k) for k,v in paths.items() if isinstance(v,str))
for parent,key in refs:
    src=Path(parent[key]).expanduser()
    if not src.is_absolute() or not src.is_file():
        print(f"[AVISO] Asset não encontrado: {src}"); continue
    digest=hashlib.sha256(src.read_bytes()).hexdigest()[:8]
    filename=f"{src.stem}-{digest}{src.suffix}"
    shutil.copy2(src,assets/filename)
    parent[key]=f"__HOME__/.config/caelestia/assets/{filename}"
    print(f"[OK] Asset Caelestia: {src.name}")
cfg.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
PY
fi
UQ="$HOME/.config/quickshell/caelestia"
SQ="/etc/xdg/quickshell/caelestia"
OV="$DIR/config/quickshell/overrides"
if [[ -d "$UQ" && -d "$SQ" ]]; then
  rm -rf "$OV"; mkdir -p "$OV"; count=0
  while IFS= read -r -d '' file; do
    rel="$(realpath --relative-to="$UQ" "$file")"
    if [[ -f "$SQ/$rel" ]] && ! cmp -s "$file" "$SQ/$rel"; then
      mkdir -p "$OV/$(dirname "$rel")"; cp -a "$file" "$OV/$rel"; ((count+=1))
    fi
  done < <(find "$UQ" -type f -name '*.qml' -print0)
  echo "[OK] Overrides QML: $count arquivo(s)."
fi
copy_tree "$HOME/.local/share/icons" "$DIR/.local/share/icons"
copy_tree "$HOME/.local/share/fonts" "$DIR/.local/share/fonts"
copy_tree "$HOME/.themes" "$DIR/.themes"
copy_tree "$HOME/.icons" "$DIR/.icons"
wall_sources=()
for p in \
  "$HOME/Pictures/Wallpapers" \
  "$HOME/Imagens/Wallpapers" \
  "$HOME/Wallpapers" \
  "$HOME/wallpapers" \
  "$HOME/.local/share/caelestia/wallpapers" \
  "$HOME/.config/caelestia/wallpapers" \
  "$HOME/.local/share/backgrounds" \
  "$HOME/.backgrounds"; do
  [[ ! -d "$p" ]] || wall_sources+=("$p")
done
printf "\nPastas de wallpapers encontradas automaticamente:\n"
if ((\${#wall_sources[@]})); then
  printf '  %s\n' "\${wall_sources[@]}"
else
  echo "  Nenhuma pasta padrão encontrada."
fi
read -r -p "Outras pastas para adicionar (separadas por :; Enter usa as encontradas): " extra_wall_dirs
if [[ -n "$extra_wall_dirs" ]]; then
  IFS=':' read -r -a extra_dirs <<< "$extra_wall_dirs"
  for p in "\${extra_dirs[@]}"; do
    [[ -n "$p" ]] || continue
    [[ "$p" == "~/"* ]] && p="$HOME/\${p#\~/}"
    [[ -d "$p" ]] || fail "Pasta de wallpapers não encontrada: $p"
    wall_sources+=("$(realpath "$p")")
  done
fi

mkdir -p "$DIR/wallpapers/static"
if ((\${#wall_sources[@]})); then
  stage="$(mktemp -d)"
  trap 'rm -rf "$stage"; rm -f "$NATIVE" "$FOREIGN"' EXIT
  declare -A seen_hashes=()
  while IFS= read -r -d '' existing; do
    h="$(sha256sum "$existing" | cut -c1-64)"
    seen_hashes["$h"]=1
  done < <(find "$DIR/wallpapers/static" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -print0)

  staged=()
  for source_dir in "\${wall_sources[@]}"; do
    while IFS= read -r -d '' image; do
      hash="$(sha256sum "$image" | cut -c1-64)"
      [[ -n "\${seen_hashes[$hash]:-}" ]] && continue
      filename="$(basename "$image")"
      candidate="$filename"
      if [[ -e "$DIR/wallpapers/static/$candidate" || -e "$stage/$candidate" ]]; then
        stem="\${filename%.*}"
        ext="\${filename##*.}"
        candidate="$stem-\${hash:0:10}.$ext"
      fi
      cp -n -- "$image" "$stage/$candidate"
      if [[ -f "$stage/$candidate" ]]; then
        staged+=("$candidate")
        seen_hashes["$hash"]=1
      fi
    done < <(find "$source_dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -print0)
  done

  if ((\${#staged[@]})); then
    printf "\nWallpapers novos encontrados (%s):\n" "\${#staged[@]}"
    printf '  %s\n' "\${staged[@]}"
    read -r -p "Adicionar essas imagens à galeria e ao GitHub? [S/n] " confirm_wallpapers
    if [[ ! "$confirm_wallpapers" =~ ^([nN]|no|NO)$ ]]; then
      cp -n -- "$stage"/* "$DIR/wallpapers/static/" 2>/dev/null || true
      echo "[OK] Wallpapers adicionados à coleção."
    else
      echo "[INFO] Inclusão de wallpapers cancelada; a coleção existente foi preservada."
    fi
  else
    echo "[INFO] Nenhum wallpaper novo: todas as imagens encontradas já existem na coleção."
  fi
  rm -rf -- "$stage"
else
  echo "[AVISO] Nenhuma pasta de wallpapers disponível. Informe uma pasta adicional na próxima execução."
fi
[[ ! -f "$DIR/update_catalog.py" ]] || python3 "$DIR/update_catalog.py"
mkdir -p "$DIR/packages" "$DIR/system"
NATIVE="$(mktemp)"; FOREIGN="$(mktemp)"
trap 'rm -f "$NATIVE" "$FOREIGN"' EXIT
pacman -Qqen | sort -u > "$NATIVE" || true
pacman -Qqem | sort -u > "$FOREIGN" || true
python3 - "$NATIVE" "$FOREIGN" "$DIR" <<'PY'
import re,sys
from pathlib import Path
native=Path(sys.argv[1]).read_text().splitlines(); aur=Path(sys.argv[2]).read_text().splitlines(); root=Path(sys.argv[3])
hw=re.compile(r"^(linux($|-)|linux-lts$|linux-zen$|linux-hardened$|intel-ucode$|amd-ucode$|nvidia($|-)|lib32-nvidia|xf86-video-|vulkan-(intel|radeon)|mesa($|-)|lib32-mesa($|-)|chwd$)")
cy=re.compile(r"^(cachyos-|linux-cachyos|scx-manager$)"); skip={"yay","yay-bin","paru","paru-debug"}
def split(items):
    normal,hardware,cachyos=[],[],[]
    for p in items:
        if not p or p in skip: continue
        if cy.match(p): cachyos.append(p)
        elif hw.match(p): hardware.append(p)
        else: normal.append(p)
    return [sorted(set(x)) for x in (normal,hardware,cachyos)]
a,ah,ac=split(native); b,bh,bc=split(aur)
files={"pacotes-arch.txt":"# Pacotes oficiais explícitos, capturados no PC principal.\n"+"\n".join(a)+"\n",
"pacotes-aur.txt":"# Pacotes AUR explícitos, capturados no PC principal.\n"+"\n".join(b)+"\n",
"packages/hardware-arch.txt":"# Kernel/microcode/GPU; revise para o hardware de destino.\n"+"\n".join(ah)+"\n",
"packages/hardware-aur.txt":"# Pacotes AUR de hardware; revise para outro PC.\n"+"\n".join(bh)+"\n",
"packages/cachyos-arch-manual.txt":"# CachyOS: revisão manual; não instalado automaticamente.\n"+"\n".join(ac)+"\n",
"packages/cachyos-aur-manual.txt":"# CachyOS/kernel: revisão manual; não instalado automaticamente.\n"+"\n".join(bc)+"\n"}
for name,data in files.items():
    p=root/name; p.parent.mkdir(parents=True,exist_ok=True); p.write_text(data,encoding="utf-8")
print(f"[OK] {len(a)} pacotes oficiais e {len(b)} AUR; hardware/CachyOS separados.")
PY
if command -v code >/dev/null 2>&1; then code --list-extensions 2>/dev/null | sort -u > "$DIR/vscode-extensions.txt" || true
elif command -v code-oss >/dev/null 2>&1; then code-oss --list-extensions 2>/dev/null | sort -u > "$DIR/vscode-extensions.txt" || true; fi
if command -v flatpak >/dev/null 2>&1; then flatpak list --app --columns=application 2>/dev/null | grep -E "^[A-Za-z0-9_.-]+$" | sort -u > "$DIR/packages/flatpak.txt" || true; fi
{
  echo "captured_at=$(date -Is)"
  . /etc/os-release 2>/dev/null || true
  echo "os=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2- | tr -d '"')"
  echo "kernel=$(uname -r)"
  command -v hyprctl >/dev/null 2>&1 && echo "hyprland=$(hyprctl version 2>/dev/null | head -n1 | xargs)"
  command -v fish >/dev/null 2>&1 && echo "fish=$(fish --version)"
  pacman -Q caelestia-shell 2>/dev/null | awk '{print "caelestia_shell_package=" $2}' || true
  pacman -Q caelestia-cli 2>/dev/null | awk '{print "caelestia_cli_package=" $2}' || true
  pacman -Q quickshell-git 2>/dev/null | awk '{print "quickshell_package=" $2}' || pacman -Q quickshell 2>/dev/null | awk '{print "quickshell_package=" $2}' || true
} > "$DIR/system/source-profile.txt"
python3 - "$DIR/config" "$HOME" <<'PY'
import sys
from pathlib import Path
root,home=Path(sys.argv[1]),sys.argv[2]
extensions={".fish",".conf",".lua",".json",".jsonc",".qml",".py",".sh",".txt",".toml",".ini",".css",".yaml",".yml"}
for p in root.rglob("*"):
    if not p.is_file() or p.suffix.lower() not in extensions: continue
    try: old=p.read_text(encoding="utf-8")
    except (UnicodeDecodeError,OSError): continue
    new=old.replace(home,"__HOME__")
    if new!=old: p.write_text(new,encoding="utf-8")
PY
find "$DIR/config/caelestia/utils" -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true
find "$DIR/config/caelestia/utils" -type f -name '*.pyc' -delete 2>/dev/null || true
if [[ -f "$DIR/config/fish/config.fish" ]] && grep -Eq 'iptables -F|ufw disable' "$DIR/config/fish/config.fish"; then
  echo "[AVISO] A função Fish do firewall deve ser revisada antes de usá-la em outro PC."
fi
cd "$DIR"; git add -A
git diff --cached --quiet && { echo "[INFO] Nenhuma alteração nova."; exit 0; }
git diff --cached --stat
read -r -p "Enviar snapshot e wallpapers ao GitHub? [S/n] " answer
[[ "$answer" =~ ^([nN]|no|NO)$ ]] && { echo "Alterações locais preparadas, mas não enviadas."; exit 0; }
git config user.name >/dev/null || fail "Configure git config --global user.name."
git config user.email >/dev/null || fail "Configure git config --global user.email."
git commit -m "chore: sync current Arch setup and wallpapers"
git push origin main
echo "[OK] Snapshot enviado; o bootstrap do outro PC já pode ser executado."
