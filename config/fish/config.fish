# Coloque isto na PRIMEIRA linha do seu ~/.config/fish/config.fish
if status --is-login
    if test (tty) = /dev/tty1
        exec Hyprland
    end
end

# Carrega coisas interativas (Starship, alias, zoxide, fastfetch)
if status is-interactive
    cat ~/.local/state/caelestia/sequences.txt 2> /dev/null
    starship init fish | source
    
    command -v direnv &> /dev/null && direnv hook fish | source
    command -v zoxide &> /dev/null && zoxide init fish --cmd cd | source

    alias syu="sudo pacman -Syu"
    alias fd="find"
    alias Rns="sudo pacman -Rns"
    alias Rdd="sudo pacman -Rdd"
    alias ls="eza --icons --group-directories-first -1"
    alias limpar="yay -Yc --noconfirm;yay -Scc --noconfirm;sudo pacman -Scc --noconfirm;sudo journalctl --vacuum-time=1d;flatpak uninstall --unused -y;rm -rf ~/.cache/thumbnails/*"
    alias erros="systemctl --failed;sudo dmesg --level=err,warn;sudo journalctl -p 4 -xb"
    
    # Substituindo o nano pelo VS Code
    alias nano="code"

    # Fastfetch aleatório na inicialização do terminal
    set -l FASTFETCH_TXT (find ~/.config/fastfetch/ascii -type f -name "*.txt" 2>/dev/null | shuf -n 1)
    if test -n "$FASTFETCH_TXT"
        fastfetch --file "$FASTFETCH_TXT" --logo-type file 2>/dev/null
    end
end

# --- FUNÇÕES ---

function code
    command code-oss --ozone-platform=x11 $argv >/dev/null 2>&1 &
end

function ff
end

function port
    echo "Estado atual do firewall:"

    if command -q ufw
        sudo ufw status verbose
    else if command -q firewall-cmd
        firewall-cmd --state
        firewall-cmd --list-all
    else if command -q iptables
        sudo iptables -S
    else
        echo "Nenhum gerenciador de firewall conhecido foi encontrado."
    end

    echo "Procurando dispositivos removíveis sem montagem..."

    if command -q udisksctl
        for dev in (lsblk -rno NAME,RM,TYPE,MOUNTPOINT | awk '$2==1 && $3=="part" && $4=="" {print $1}')
            echo "Montando /dev/$dev..."
            udisksctl mount -b /dev/$dev
        end
    end

    echo "Verificação concluída. Nenhuma regra do firewall foi alterada."
end
function arrumar_app
    echo "🔍 Janelas ativas no momento:"
    
    set -l pids (hyprctl clients | grep "pid:" | awk '{print $2}')
    set -l classes (hyprctl clients | grep "class:" | awk '{print $2}')
    
    set -l count (count $pids)
    if test $count -eq 0
        echo "Nenhuma janela ativa encontrada."
        return
    end
    
    for i in (seq 1 $count)
        echo "[$i] " $classes[$i] " (PID: " $pids[$i] ")"
    end
    
    echo ""
    read -p 'echo "👉 Digite o número do app para consertar a tela (ou Enter para sair): "' num
    
    if test -z "$num"; or not string match -q -r '^[0-9]+$' "$num"
        echo "Operação cancelada."
        return
    end
    
    if test $num -lt 1; or test $num -gt $count
        echo "Número inválido!"
        return
    end
    
    set -l alvo_pid $pids[$num]
    set -l alvo_class $classes[$num]
    
    echo "⚙️  Processando $alvo_class (PID: $alvo_pid)..."
    
    set -l cmd_full (cat /proc/$alvo_pid/cmdline | tr "\0" " ")
    set -l bin_name (echo $cmd_full | awk '{print $1}')
    
    echo "🛑 Reiniciando a janela..."
    kill -9 $alvo_pid
    sleep 1
    
    echo "🚀 Abrindo com a resolução original forçada (X11)..."
    env GDK_BACKEND=x11 QT_QPA_PLATFORM=xcb ELECTRON_OZONE_PLATFORM_HINT=auto $bin_name --ozone-platform=x11 >/dev/null 2>&1 &
    
    echo "✅ Concluído! A interface do $alvo_class deve estar normal agora."
end

# --- TRANSPARENCIA INTELIGENTE ---

function limpo
    set -l cfg "$HOME/.config/kitty/kitty.conf"
    set -l state_dir "$HOME/.cache/kitty-limpo"
    set -l color_backup "$state_dir/colors.conf"

    # Verifica dependencias antes de alterar qualquer coisa
    if not command -q grim
        echo "ERRO: instale grim com: sudo pacman -S grim"
        return 1
    end

    if not python -c 'from PIL import Image' >/dev/null 2>&1
        echo "ERRO: instale python-pillow com pacman."
        return 1
    end

    if not kitty @ get-colors >/dev/null 2>&1
        echo "ERRO: Kitty Remote Control nao esta disponivel."
        return 1
    end

    mkdir -p "$state_dir" "$HOME/.config/kitty"

    # Guarda as cores originais apenas na primeira ativacao
    if not test -s "$color_backup"
        if not kitty @ get-colors > "$color_backup" 2>/dev/null
            rm -f "$color_backup"
            echo "ERRO: nao foi possivel salvar as cores originais."
            return 1
        end
    end

    # Atualiza a configuracao persistente
    if test -f "$cfg"
        if grep -qE '^[[:space:]]*background_opacity[[:space:]]+' "$cfg"
            sed -i -E 's/^[[:space:]]*background_opacity[[:space:]]+.*/background_opacity 0.0/' "$cfg"
        else
            printf '\nbackground_opacity 0.0\n' >> "$cfg"
        end

        if grep -qE '^[[:space:]]*dynamic_background_opacity[[:space:]]+' "$cfg"
            sed -i -E 's/^[[:space:]]*dynamic_background_opacity[[:space:]]+.*/dynamic_background_opacity yes/' "$cfg"
        else
            printf 'dynamic_background_opacity yes\n' >> "$cfg"
        end
    else
        printf 'background_opacity 0.0\ndynamic_background_opacity yes\n' > "$cfg"
    end

    # Ativa transparencia total
    if not kitty @ set-background-opacity --all 0.0 2>/dev/null
        echo "ERRO: nao consegui ativar a transparencia."
        stop
        return 1
    end

    sleep 0.4

    # Captura o wallpaper atualmente visivel
    set -l shot (mktemp --suffix=.png)

    if not grim "$shot"
        rm -f "$shot"
        echo "ERRO: nao foi possivel capturar a tela."
        stop
        return 1
    end

    # Calcula a luminosidade mediana da imagem
    set -l mode (python -c '
import sys
from statistics import median
from PIL import Image

img = Image.open(sys.argv[1]).convert("RGB")
img.thumbnail((160, 160))

def linear(v):
    v = v / 255.0
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

values = [
    0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    for r, g, b in img.get_flattened_data()
]

m = median(values)
white_contrast = 1.05 / (m + 0.05)
dark_contrast = (m + 0.05) / (0.005 + 0.05)

print("on-dark" if white_contrast >= dark_contrast else "on-light")
' "$shot")

    rm -f "$shot"

    if test "$mode" = on-dark
        # Wallpaper escuro: letras e cores claras
        set -f fg "#F8FAFC"
        set -f palette \
            color0=#CBD5E1 color1=#FF7B72 \
            color2=#7EE787 color3=#F9E2AF \
            color4=#79C0FF color5=#D2A8FF \
            color6=#56D4DD color7=#FFFFFF \
            color8=#A6ADC8 color9=#FFA198 \
            color10=#A5D6FF color11=#FFE6A6 \
            color12=#A8C7FF color13=#DDB6FF \
            color14=#A4F4E4 color15=#FFFFFF
    else if test "$mode" = on-light
        # Wallpaper claro: letras e cores escuras
        set -f fg "#101318"
        set -f palette \
            color0=#374151 color1=#B42318 \
            color2=#166534 color3=#854D0E \
            color4=#1D4ED8 color5=#7E22CE \
            color6=#0E7490 color7=#4B5563 \
            color8=#6B7280 color9=#991B1B \
            color10=#14532D color11=#713F12 \
            color12=#1E40AF color13=#6B21A8 \
            color14=#155E75 color15=#111827
    else
        echo "ERRO: nao consegui analisar as cores."
        stop
        return 1
    end

    # Aplica cores em todas as janelas Kitty
    if not kitty @ set-colors --all \
        "foreground=$fg" \
        "cursor=$fg" \
        "selection_foreground=$fg" \
        $palette
        echo "ERRO: falha ao aplicar a paleta."
        stop
        return 1
    end

    echo " "
    echo "OK: MODO LIMPO INTELIGENTE ATIVADO"
    echo "Wallpaper analisado: $mode"
    echo "Cor principal: $fg"
    echo "Transparencia: 100%"
    echo "Digite stop para restaurar tudo."
end


function stop
    set -l cfg "$HOME/.config/kitty/kitty.conf"
    set -l state_dir "$HOME/.cache/kitty-limpo"
    set -l color_backup "$state_dir/colors.conf"

    # Recupera a paleta original
    if test -s "$color_backup"
        if kitty @ set-colors --all "$color_backup" 2>/dev/null
            rm -f "$color_backup"
            rmdir "$state_dir" 2>/dev/null
            echo "Cores originais restauradas."
        else
            echo "AVISO: nao consegui restaurar as cores."
        end
    else
        echo "Nenhuma paleta salva para restaurar."
    end

    # Preserva o comportamento original do stop: 0.78
    if test -f "$cfg"
        if grep -qE '^[[:space:]]*background_opacity[[:space:]]+' "$cfg"
            sed -i -E 's/^[[:space:]]*background_opacity[[:space:]]+.*/background_opacity 0.78/' "$cfg"
        else
            printf '\nbackground_opacity 0.78\n' >> "$cfg"
        end
    else
        mkdir -p "$HOME/.config/kitty"
        printf 'background_opacity 0.78\n' > "$cfg"
    end

    kitty @ set-background-opacity --all 0.78 2>/dev/null

    echo "MODO LIMPO DESATIVADO."
    echo "Opacidade restaurada para 0.78."
end



# Atlas Terminal tools (installed with backup)
source "$HOME/.config/fish/functions/atlas-tools.fish"
