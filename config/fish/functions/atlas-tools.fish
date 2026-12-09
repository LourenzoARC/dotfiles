# Atlas Terminal tools — loaded after the user's existing config.fish.
# The original Caelestia Python package and /usr/local/bin/color are preserved.

function _atlas_mood
    if command -q caelestia-mood
        command caelestia-mood $argv
    else if command -q caelestia
        command caelestia mood $argv
    else
        echo "Caelestia Mood não foi encontrado." >&2
        return 127
    end
end

function color --description 'Menu amigável para os perfis de cor do Caelestia Mood'
    if test (count $argv) -gt 0
        _atlas_mood $argv
        return $status
    end

    while true
        set_color --bold cyan
        echo "\n╭─ COLOR CONTROL · CAELESTIA MOOD"
        set_color normal
        echo "│ Perfil atual:"
        _atlas_mood status
        echo "│"
        echo "│ 1  Listar perfis       2  Aplicar perfil"
        echo "│ 3  Escuridão           4  Saturação"
        echo "│ 5  Calor               6  Modo claro/escuro/auto"
        echo "│ 7  Variante            8  Ajustar horário automático"
        echo "│ 9  Zerar ajustes        0  Sair"
        set_color --bold cyan
        read -P '╰─ color> ' choice
        set_color normal
        or return 0

        switch "$choice"
            case 1
                _atlas_mood list
            case 2
                _atlas_mood list
                read -P 'Nome exato do perfil: ' profile
                or continue
                if test -n "$profile"
                    _atlas_mood set "$profile"
                end
            case 3 4 5
                switch "$choice"
                    case 3
                        set -f key escuro
                        set -f label 'Escuridão (-1 a 1; 0 normal)'
                    case 4
                        set -f key saturacao
                        set -f label 'Saturação (-1 a 1; 0 normal)'
                    case 5
                        set -f key calor
                        set -f label 'Calor (-1 a 1; 0 normal)'
                end
                read -P "$label: " value
                or continue
                if test -n "$value"
                    _atlas_mood "$key" "$value"
                end
            case 6
                echo 'Valores: escuro | claro | auto'
                read -P 'Modo: ' value
                or continue
                if test -n "$value"
                    _atlas_mood modo "$value"
                end
            case 7
                echo 'Informe uma variante suportada pelo Caelestia (ex.: neutral, tonal-spot, vibrant).'
                read -P 'Variante: ' value
                or continue
                if test -n "$value"
                    _atlas_mood variante "$value"
                end
            case 8
                echo '1 = ligar | 2 = desligar | 3 = aplicar perfil do horário agora'
                read -P 'Escolha: ' value
                or continue
                switch "$value"
                    case 1
                        _atlas_mood hora on
                    case 2
                        _atlas_mood hora off
                    case 3
                        _atlas_mood hora agora
                    case '*'
                        echo 'Opção inválida.'
                end
            case 9
                read -P 'Zerar os ajustes manuais do perfil atual? [s/N] ' confirm
                if string match -qi 's*' -- "$confirm"
                    _atlas_mood reset
                end
            case 0 q Q
                return 0
            case '*'
                echo 'Opção inválida.'
        end
    end
end

function limpo --description 'Ativa transparência Kitty com contraste baseado no wallpaper do Caelestia'
    if not command -q python3
        echo 'Python 3 não encontrado.' >&2
        return 127
    end
    command python3 "$HOME/.local/bin/atlas-wallpaper-color.py" apply $argv
end

function stop --description 'Restaura cores e opacidade originais do Kitty após limpo'
    command python3 "$HOME/.local/bin/atlas-wallpaper-color.py" restore
end

function ff --description 'Diagnóstico detalhado de hardware, recursos e sessão Linux'
    set_color --bold cyan
    echo '\n╭─ ATLAS · DIAGNÓSTICO DO SISTEMA'
    set_color normal
    if command -q fastfetch
        fastfetch
    end
    echo '\n── Sistema'
    uname -a
    echo "Sessão: $XDG_SESSION_TYPE · Desktop: $XDG_CURRENT_DESKTOP · Shell: $FISH_VERSION"
    if command -q hyprctl
        hyprctl version 2>/dev/null | head -n 4
    end
    echo '\n── CPU'
    if command -q lscpu
        lscpu | grep -E '^(Model name|CPU\(s\)|Thread|Core|Socket|CPU MHz|CPU max MHz):' | head -n 12
    end
    echo '\n── Memória e swap'
    free -h
    if command -q swapon
        swapon --show
    end
    echo '\n── Armazenamento'
    df -hT -x tmpfs -x devtmpfs
    if command -q lsblk
        lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS,MODEL
    end
    echo '\n── Temperaturas'
    if command -q sensors
        sensors 2>/dev/null | head -n 45
    else
        echo 'lm_sensors não instalado; temperaturas não consultadas.'
    end
    echo '\n── GPU'
    if command -q nvidia-smi
        nvidia-smi
    else if command -q rocminfo
        rocminfo 2>/dev/null | grep -E 'Name:|Marketing Name:' | head -n 12
    else if command -q lspci
        lspci | grep -Ei 'VGA|3D|Display'
    end
    echo '\n── Carga e processos'
    uptime
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 12
    echo '\n── Rede'
    if command -q ip
        ip -brief address
    end
    echo '\nDiagnóstico concluído. Nenhuma configuração foi alterada.'
end

function erros --description 'Mostra serviços falhos e erros recentes do boot atual'
    set_color --bold cyan
    echo '\n╭─ ATLAS · ERROS DO SISTEMA'
    set_color normal
    echo '\n── Serviços com falha'
    systemctl --failed --no-pager
    echo '\n── Erros do boot atual (últimas 100 linhas)'
    journalctl -b -p err --no-pager -n 100
    echo '\n── Avisos do kernel (se acessíveis)'
    if command -q journalctl
        journalctl -k -b -p warning --no-pager -n 50 2>/dev/null
    end
    echo '\nConsulta somente leitura; nada foi reiniciado ou alterado.'
end

function port --description 'Audita portas e firewall sem desativar regras de segurança'
    set_color --bold cyan
    echo '\n╭─ ATLAS · AUDITORIA DE PORTAS'
    set_color normal
    echo '\n── Sockets TCP/UDP em escuta'
    if command -q ss
        ss -tulpn
    else
        echo 'O comando ss não está disponível.'
    end
    echo '\n── UFW'
    if command -q ufw
        ufw status verbose
    else
        echo 'UFW não instalado.'
    end
    echo '\n── nftables'
    if command -q nft
        if sudo -n true 2>/dev/null
            sudo -n nft list ruleset 2>/dev/null | head -n 100
        else
            echo 'Regras nftables exigem permissão administrativa; não foi solicitado sudo.'
        end
    else
        echo 'nftables não encontrado.'
    end
    echo '\nAuditoria somente leitura: nenhuma porta foi aberta e nenhum firewall foi alterado.'
end

function limpar --description 'Limpeza seletiva com confirmação e preservação do cache de pacotes'
    set_color --bold cyan
    echo '\n╭─ ATLAS · LIMPEZA SEGURA'
    set_color normal
    echo 'A limpeza não remove pacotes instalados, configurações pessoais ou todo o cache do Pacman.'
    if test -d "$HOME/.cache"
        du -sh "$HOME/.cache" 2>/dev/null
    end
    if test -d "$HOME/.cache/thumbnails"
        du -sh "$HOME/.cache/thumbnails" 2>/dev/null
    end
    echo '\nAções: miniaturas antigas; versões antigas do cache Pacman (mantém 2); journal com mais de 14 dias.'
    read -P 'Prosseguir? [s/N] ' confirm
    if not string match -qi 's*' -- "$confirm"
        echo 'Cancelado. Nenhum arquivo foi removido.'
        return 0
    end

    if test -d "$HOME/.cache/thumbnails"
        find "$HOME/.cache/thumbnails" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
        echo 'Miniaturas temporárias removidas.'
    end
    if command -q paccache
        sudo paccache -rk2
    else
        echo 'paccache não instalado; cache do Pacman preservado.'
    end
    if command -q journalctl
        sudo journalctl --vacuum-time=14d
    end
    echo 'Limpeza concluída.'
end

function arrumar_app --description 'Lista janelas Hyprland e permite fechá-las de forma graciosa'
    if not command -q hyprctl
        echo 'Hyprland não está disponível.' >&2
        return 1
    end
    if not command -q jq
        echo 'Instale jq para listar as janelas: sudo pacman -S jq' >&2
        return 1
    end
    set -l clients (hyprctl -j clients | jq -r '.[] | [.address, .class, (.title | gsub("\\t|\\n"; " ")), (.pid|tostring)] | @tsv')
    if test (count $clients) -eq 0
        echo 'Nenhuma janela encontrada.'
        return 0
    end
    set -l i 1
    for entry in $clients
        set -l fields (string split \t -- "$entry")
        printf '[%d] %-24s PID=%s  %s\n' $i "$fields[2]" "$fields[4]" "$fields[3]"
        set i (math $i + 1)
    end
    read -P 'Número da janela para fechar (Enter cancela): ' choice
    or return 0
    if not string match -rq '^[0-9]+$' -- "$choice"; or test "$choice" -lt 1; or test "$choice" -gt (count $clients)
        echo 'Operação cancelada ou número inválido.'
        return 0
    end
    set -l fields (string split \t -- "$clients[$choice]")
    echo "Janela selecionada: $fields[2] — $fields[3]"
    read -P 'Fechar normalmente? Salve seu trabalho antes. [s/N] ' confirm
    if string match -qi 's*' -- "$confirm"
        hyprctl dispatch closewindow "address:$fields[1]"
    else
        echo 'Cancelado.'
    end
end

function syu --description 'Atualiza o Arch Linux usando sincronização completa'
    echo 'Atualização completa do sistema (pacman -Syu).'
    read -P 'Continuar? [s/N] ' confirm
    if string match -qi 's*' -- "$confirm"
        sudo pacman -Syu
    else
        echo 'Atualização cancelada.'
    end
end

function otimizar --description 'Executa manutenção conservadora e reversível para SSD/cache'
    set_color --bold cyan
    echo '\n╭─ ATLAS · MANUTENÇÃO CONSERVADORA'
    set_color normal
    echo 'Esta rotina não desativa serviços, não altera sysctl e não mata processos.'
    echo 'Ações possíveis: TRIM em unidades que suportam descarte, manter 2 versões do cache Pacman e limitar journal a 14 dias.'
    echo '\n── Discos e suporte a TRIM'
    if command -q lsblk
        lsblk -D -o NAME,TYPE,DISC-GRAN,DISC-MAX,MODEL
    end
    echo '\n── Maiores processos no momento'
    ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 10
    read -P '\nExecutar a manutenção disponível? [s/N] ' confirm
    if not string match -qi 's*' -- "$confirm"
        echo 'Cancelado. Nenhuma alteração realizada.'
        return 0
    end

    if command -q fstrim
        sudo fstrim -av
    else
        echo 'fstrim não está instalado; etapa TRIM ignorada.'
    end
    if command -q paccache
        sudo paccache -rk2
    else
        echo 'paccache não instalado; cache do Pacman preservado.'
    end
    if command -q journalctl
        sudo journalctl --vacuum-time=14d
    end
    echo '\nManutenção concluída. Nenhum serviço foi desativado.'
end

function atlas-help --description 'Mostra os comandos Atlas disponíveis'
    set_color --bold cyan
    echo '\n╭─ ATLAS TERMINAL'
    set_color normal
    echo 'color       Menu de cores e perfis Caelestia; também aceita os subcomandos originais.'
    echo 'limpo       Transparência Kitty com foreground adaptado ao wallpaper Caelestia.'
    echo 'limpo --total  Transparência total (menos legível em wallpapers complexos).'
    echo 'stop        Restaura a paleta e opacidade anteriores ao limpo.'
    echo 'ff          Diagnóstico detalhado de hardware e recursos (somente leitura).'
    echo 'erros       Serviços falhos e erros recentes do journal.'
    echo 'port        Auditoria de portas e firewall (somente leitura).'
    echo 'limpar      Limpeza seletiva com confirmação.'
    echo 'arrumar_app Lista janelas e permite fechá-las normalmente.'
    echo 'syu         Atualização completa do Arch, com confirmação.'
    echo 'otimizar    TRIM de SSD e manutenção conservadora com confirmação.'
    echo '\nExemplos: color status | color list | color escuro 0.2 | limpo --opacity 0.18'
end
