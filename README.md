<div align="center">

<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=0:080d18,45:172554,100:312e81&height=205&section=header&text=DOTFILES&fontSize=50&fontColor=F8FAFC&animation=fadeIn&fontAlignY=36&desc=ARCH%20LINUX%20%E2%80%A2%20HYPRLAND%20%E2%80%A2%20CAELeSTIA&descAlignY=60&descSize=14" alt="Arch Linux dotfiles" />

<img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=500&size=16&duration=2800&pause=1000&color=93C5FD&center=true&vCenter=true&width=760&lines=Personal+Arch+Linux+workstation;Configuration+as+code;Reproducible+desktop+environment" alt="Descrição animada do projeto" />

<p>
  <a href="https://github.com/LourenzoARC/LourenzoARC"><img src="https://img.shields.io/badge/maintainer-LourenzoARC-334155?style=flat-square&logo=github&logoColor=white" alt="Maintainer" /></a>
  <img src="https://img.shields.io/badge/platform-Arch%20Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux" />
  <img src="https://img.shields.io/github/last-commit/LourenzoARC/dotfiles?style=flat-square&label=last%20commit&color=475569" alt="Last commit" />
  <img src="https://img.shields.io/github/actions/workflow/status/LourenzoARC/dotfiles/validate-shell.yml?branch=main&style=flat-square&label=shell%20checks" alt="Shell checks" />
  <img src="https://img.shields.io/github/repo-size/LourenzoARC/dotfiles?style=flat-square&label=repository%20size&color=475569" alt="Repository size" />
</p>

<img src="https://skillicons.dev/icons?i=arch,linux,bash,python,git,github,neovim&theme=dark" alt="Technology stack" />

</div>

# Arch Linux Workstation

Repositório de configuração da minha estação de trabalho Linux. O objetivo é manter o ambiente **versionado, documentado e reproduzível**: registrar o estado do computador principal, sincronizar configurações e reconstruir a mesma experiência em uma instalação nova de Arch Linux.

O ambiente é baseado em **Arch Linux, Wayland, Hyprland e Caelestia**, com personalizações de terminal, shell, ícones, fontes, ferramentas de desenvolvimento e wallpapers.

## Índice

- [Visão geral](#visão-geral)
- [Ambiente](#ambiente)
- [Sincronizar o computador principal](#sincronizar-o-computador-principal)
- [Instalar em outro computador](#instalar-em-outro-computador)
- [Modos de instalação](#modos-de-instalação)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Personalização do Caelestia](#personalização-do-caelestia)
- [Compatibilidade e segurança](#compatibilidade-e-segurança)
- [Galeria de wallpapers](#galeria-de-wallpapers)

## Visão geral

O repositório é organizado em quatro grupos:

| Grupo | Responsabilidade |
|:--|:--|
| Configurações | Arquivos do Hyprland, Fish, Kitty, Fastfetch e demais aplicações |
| Identidade visual | Ícones, fontes, temas, imagens do Caelestia e wallpapers |
| Automação | Scripts para sincronizar a máquina de origem e instalar em uma máquina nova |
| Manifestos | Pacotes nativos, AUR, Flatpak, extensões e informações de versão |

A máquina principal é a fonte de verdade. Sempre que uma configuração ou wallpaper mudar, execute primeiro o sincronizador nela e envie o snapshot atualizado ao GitHub. A máquina de destino instala o estado versionado no repositório.

## Ambiente

| Camada | Tecnologia |
|:--|:--|
| Sistema operacional | Arch Linux |
| Sessão gráfica | Wayland |
| Gerenciador de janelas | Hyprland |
| Shell desktop | Caelestia / Quickshell |
| Terminal | Kitty |
| Shell interativo | Fish |
| Editor | Neovim |
| Informações do sistema | Fastfetch |
| Monitor de recursos | Btop |
| Automação | Bash e Python |
| Controle de versão | Git |

## Sincronizar o computador principal

Execute esta etapa no computador que já contém as personalizações corretas. O script coleta o estado atual e prepara um commit com as alterações.

### 1. Instalar as ferramentas necessárias

```bash
sudo pacman -S --needed --noconfirm curl git
```

### 2. Baixar e executar o sincronizador

```bash
curl -fsSL \
  https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/tools/sync-current-arch.sh \
  -o /tmp/dotfiles-sync.sh

bash /tmp/dotfiles-sync.sh
```

Durante a execução, o sincronizador procura automaticamente pastas comuns de wallpapers (como `~/Pictures/Wallpapers`, `~/Imagens/Wallpapers`, `~/Wallpapers` e pastas de wallpapers do Caelestia). Também aceita várias pastas extras separadas por `:`. Ele compara hashes para evitar duplicatas, mostra a lista de imagens novas e pede confirmação antes de adicioná-las. O script também:

- captura as configurações selecionadas em `~/.config`;
- exporta o `shell.json` do Caelestia e copia os arquivos de imagem referenciados por ele;
- registra QML local que difere da versão instalada do Quickshell;
- coleta ícones, temas e fontes do usuário;
- registra pacotes oficiais, AUR, Flatpak e extensões do VS Code;
- separa pacotes de kernel, microcode, GPU e CachyOS para revisão;
- atualiza a galeria e apresenta o resumo antes do envio.

O sincronizador não envia nada sem apresentar as alterações e pedir confirmação. O envio exige autenticação Git com permissão de escrita no repositório.

## Instalar em outro computador

Em uma instalação nova de **Arch Linux ou derivado**, execute o bootstrap abaixo. Ele baixa o repositório e inicia o instalador.

```bash
sudo pacman -S --needed --noconfirm curl git

curl -fsSL \
  https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/bootstrap.sh \
  -o /tmp/dotfiles-bootstrap.sh

bash /tmp/dotfiles-bootstrap.sh
```

O instalador executa a atualização do sistema, instala os pacotes registrados, aplica as configurações e instala os wallpapers em:

```text
~/Pictures/Wallpapers/Dotfiles/
```

As configurações que já existirem no computador de destino são copiadas para:

```text
~/.local/state/dotfiles-backup/
```

O processo requer conexão com a internet, usuário com acesso a `sudo` e uma instalação funcional de Arch Linux. O helper AUR é preparado quando necessário.

## Modos de instalação

Depois de clonar o repositório, é possível executar somente uma parte do processo:

```bash
cd ~/dotfiles

# Instalar somente configurações, ícones, fontes e wallpapers
bash install.sh --configs-only

# Instalar somente os pacotes registrados
bash install.sh --packages-only

# Instalar pacotes e aplicar configurações
bash install.sh --full
```

Pacotes específicos de kernel e hardware ficam fora da instalação padrão. Para incluí-los, revise primeiro os manifestos e execute:

```bash
bash install.sh --full --include-hardware
```

## Estrutura do repositório

| Caminho | Conteúdo |
|:--|:--|
| `config/hypr/` | Configurações do Hyprland |
| `config/fish/` | Fish Shell, aliases e funções |
| `config/kitty/` | Configuração do terminal |
| `config/fastfetch/` | Perfil, módulos e artes do Fastfetch |
| `config/btop/` | Tema e configurações do Btop |
| `config/caelestia/` | Preferências, assets e utilitários do Caelestia |
| `config/quickshell/overrides/` | QML personalizado, condicionado à versão instalada |
| `.local/share/icons/` | Ícones instalados no escopo do usuário |
| `.local/share/fonts/` | Fontes instaladas no escopo do usuário |
| `.themes/` e `.icons/` | Temas e ícones legados do usuário |
| `wallpapers/static/` | Coleção de wallpapers versionados |
| `packages/` | Manifestos Flatpak, hardware e CachyOS |
| `system/source-profile.txt` | Versões e dados técnicos não identificáveis da máquina de origem |
| `tools/sync-current-arch.sh` | Sincronização da máquina principal |
| `bootstrap.sh` | Entrada de instalação em outro computador |
| `install.sh` | Instalador com backup e modos seletivos |
| `update_catalog.py` | Geração da galeria do README |
| `pacotes-arch.txt` | Pacotes oficiais explicitamente instalados |
| `pacotes-aur.txt` | Pacotes AUR explicitamente instalados |
| `vscode-extensions.txt` | Extensões do VS Code |

## Personalização do Caelestia

O arquivo principal de preferências é:

```bash
nano ~/.config/caelestia/shell.json
```

O sincronizador preserva o JSON completo e exporta para o repositório as imagens referenciadas em `general.logo` e `paths`. Isso evita depender de caminhos específicos de uma instalação Python, como `/usr/lib/pythonX.Y/site-packages`.

Exemplo mínimo de estrutura:

```json
{
  "appearance": {
    "transparency": {
      "enabled": false
    }
  },
  "general": {
    "apps": {
      "terminal": ["kitty"]
    },
    "logo": "/caminho/para/sua/logo.png"
  },
  "paths": {
    "lockNoNotifsPic": "/caminho/para/imagem-bloqueio.png",
    "noNotifsPic": "/caminho/para/imagem-sem-notificacoes.png"
  }
}
```

Não substitua o arquivo inteiro por um exemplo reduzido: mantenha as demais chaves e preferências existentes. Faça uma cópia antes de editar manualmente:

```bash
cp ~/.config/caelestia/shell.json \
   ~/.config/caelestia/shell.json.bak
```

Depois de instalar, escolha um wallpaper da coleção e ative o esquema dinâmico:

```bash
caelestia wallpaper -f "$HOME/Pictures/Wallpapers/Dotfiles/NOME_DA_IMAGEM"
caelestia scheme set -n dynamic
```

## Compatibilidade e segurança

- O projeto é direcionado a Arch Linux e derivados; não é um instalador genérico para Debian, Fedora ou Windows.
- O instalador não troca kernel, bootloader, firmware, repositórios CachyOS ou regras de firewall.
- Kernel, microcode e drivers de GPU são mantidos em manifestos separados para revisão no computador de destino.
- Personalizações QML e utilitários Python do Caelestia só são aplicados quando as versões dos componentes correspondentes coincidem com o snapshot da máquina de origem.
- Configurações existentes são copiadas para uma pasta de backup antes da aplicação.
- Revise funções e scripts locais antes de executar comandos administrativos em uma máquina diferente.

O snapshot precisa ser atualizado no computador principal antes de reproduzir o ambiente em outro dispositivo. Assim, o repositório permanece como referência para a configuração mais recente.

## Galeria de wallpapers

As miniaturas abaixo fazem parte do repositório. Selecione uma imagem para abrir o arquivo original em tamanho completo.

<!-- WALLPAPER_CATALOG_START -->
<div align="center">
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%284%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%284%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%286%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%286%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/carboy%20%281%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/carboy%20%281%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/97v44by5mjrh1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/97v44by5mjrh1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/h9si63gj6wdd1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/h9si63gj6wdd1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/olorebah.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/olorebah.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%285%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%285%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eye.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eye.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/cbd0145b-9ee0-44eb-ae0e-5814db3681c9_upscaled.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/cbd0145b-9ee0-44eb-ae0e-5814db3681c9_upscaled.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1369866.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1369866.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/putz%5B.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/putz%5B.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1095258.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1095258.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%288%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%288%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%283%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%283%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%282%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%282%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/cargirl.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/cargirl.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Screenshot%202026-11-04%20at%2017-06-41%20Baixar%20Bandaamericana%20de%20pop%20Jackson%205%20no%20show%20de%20Ed%20Sullivan.%20Pap%C3%A9is%20de%20Parede%20Wallpapers.com%281%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Screenshot%202026-11-04%20at%2017-06-41%20Baixar%20Bandaamericana%20de%20pop%20Jackson%205%20no%20show%20de%20Ed%20Sullivan.%20Pap%C3%A9is%20de%20Parede%20Wallpapers.com%281%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/781636.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/781636.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/pixiewall-fgqct2-6144x3456.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/pixiewall-fgqct2-6144x3456.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_woman_lying_on_a_pile_of_books.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_woman_lying_on_a_pile_of_books.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1293921.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1293921.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_drawing_on_a_spiral_bound_notebook.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_drawing_on_a_spiral_bound_notebook.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405994.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405994.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a4ajdl6cipsh1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a4ajdl6cipsh1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%281%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome%20%281%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/3omovu61o9yh1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/3omovu61o9yh1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image-22dbc468.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image-22dbc468.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/723775.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/723775.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wallhaven-0qrgwr.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wallhaven-0qrgwr.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/746018.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/746018.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/color.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/color.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/plane.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/plane.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers-24b1aa81.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers-24b1aa81.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/MONSTER_3.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/MONSTER_3.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/By_discord.ggLWallpapers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/By_discord.ggLWallpapers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1002335410-6c2bc691.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1002335410-6c2bc691.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/oteste1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/oteste1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers9.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers9.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/pixiewall-i90m6u-3840x2160.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/pixiewall-i90m6u-3840x2160.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wallhaven4.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wallhaven4.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732939.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732939.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ababa%20%281%29%20%28C%C3%B3pia%29.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ababa%20%281%29%20%28C%C3%B3pia%29.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/anime_girl.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/anime_girl.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_girl_and_a_dog.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_girl_and_a_dog.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/dmkse09-b739a814-5811-4a93-a900-7d61597bc129%281%29%281%29%20%281%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/dmkse09-b739a814-5811-4a93-a900-7d61597bc129%281%29%281%29%20%281%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1059447.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1059447.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_man_with_a_guitar.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_man_with_a_guitar.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/By_discord.ggWallpapers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/By_discord.ggWallpapers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image0%20%283%29.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image0%20%283%29.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/690686.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/690686.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wlop-hd-wallpaper-to-download-female-anime-character-illustration-female-anime-character-holding-a-bow-3d-wallpaper-free-download-for-pc.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wlop-hd-wallpaper-to-download-female-anime-character-illustration-female-anime-character-holding-a-bow-3d-wallpaper-free-download-for-pc.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/335857.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/335857.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/justice.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/justice.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/brave.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/brave.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/park.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/park.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420278.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420278.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Paisagem.........jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Paisagem.........jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/903061.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/903061.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594251-lie-to-me-wallpapers.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594251-lie-to-me-wallpapers.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1287023.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1287023.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/train_stop_underwater.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/train_stop_underwater.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/blue-girl-among-flowers.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/blue-girl-among-flowers.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420281.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420281.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/person.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/person.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420274.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420274.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_colorful_mask_on_a_black_background.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_colorful_mask_on_a_black_background.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/thumb-1920-841345.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/thumb-1920-841345.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/abandoned.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/abandoned.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/994928.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/994928.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/my-neighbor-totoro-sunflowers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/my-neighbor-totoro-sunflowers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_man_and_woman_holding_umbrellas_in_the_rain_01.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a_cartoon_of_a_man_and_woman_holding_umbrellas_in_the_rain_01.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp2362185-the-jackson-5-wallpaper.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp2362185-the-jackson-5-wallpaper.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp3016918-the-jackson-5-wallpaper.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp3016918-the-jackson-5-wallpaper.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/23bqf468wdod1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/23bqf468wdod1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1406260.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1406260.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856995.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856995.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405791.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405791.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp2362224-the-jackson-5-wallpaper.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp2362224-the-jackson-5-wallpaper.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856964.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856964.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-09-30%20at%2019.07.09.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-09-30%20at%2019.07.09.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856975.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856975.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856993.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856993.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732891.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732891.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1002335410.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1002335410.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/e4a7b27b0ca061d555f98bdd42bf25f7.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/e4a7b27b0ca061d555f98bdd42bf25f7.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-08-08%20at%2011.50.43.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-08-08%20at%2011.50.43.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856984.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856984.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/laoj4jcl6wdd1.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/laoj4jcl6wdd1.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/space_girl.webp" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/space_girl.webp" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1356810.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1356810.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594381-lie-to-me-wallpapers.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594381-lie-to-me-wallpapers.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420275.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420275.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eat-sleep-code-1920x1080-16019.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eat-sleep-code-1920x1080-16019.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1857007.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1857007.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/991984.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/991984.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-03-02%20at%2012.38.30.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-03-02%20at%2012.38.30.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashib.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashib.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/black_car_girl.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/black_car_girl.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/arch-eagle.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/arch-eagle.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/961688.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/961688.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a4801e8a7696debe1b70ba2beaa5a03b.0000000.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a4801e8a7696debe1b70ba2beaa5a03b.0000000.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/images.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/images.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/26ef46a3f94f09ff5ff2837e75bb1d16.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/26ef46a3f94f09ff5ff2837e75bb1d16.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856985.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856985.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a5cb1eae54f9b659d511a341b555f6a8.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a5cb1eae54f9b659d511a341b555f6a8.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/456baa72970c272169f0b4a5bbb152fd.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/456baa72970c272169f0b4a5bbb152fd.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/123.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/123.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashibd.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashibd.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
</div>
<!-- WALLPAPER_CATALOG_END -->

