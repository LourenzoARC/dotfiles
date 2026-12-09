<div align="center">

<img width="100%" src="https://capsule-render.vercel.app/api?type=waving&color=0:0b1020,45:312e81,100:0f172a&height=210&section=header&text=DOTFILES&fontSize=52&fontColor=ffffff&animation=fadeIn&fontAlignY=35&desc=ARCH%20LINUX%20%E2%80%A2%20HYPRLAND%20%E2%80%A2%20CAELeSTIA&descAlignY=59&descSize=16" alt="Banner animado Dotfiles" />

<a href="https://github.com/LourenzoARC/dotfiles">
  <img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=600&size=18&duration=2600&pause=900&color=A78BFA&center=true&vCenter=true&width=760&lines=Meu+ambiente+Linux%2C+do+meu+jeito;Arch+Linux+%7C+Hyprland+%7C+Caelestia;Configs%2C+scripts+e+wallpapers" alt="Texto animado" />
</a>

<p>
  <img src="https://img.shields.io/github/stars/LourenzoARC/dotfiles?style=for-the-badge&logo=github&label=STARS&color=8b5cf6" alt="Estrelas" />
  <img src="https://img.shields.io/github/last-commit/LourenzoARC/dotfiles?style=for-the-badge&logo=git&label=LAST%20COMMIT&color=64748b" alt="Último commit" />
  <img src="https://img.shields.io/github/repo-size/LourenzoARC/dotfiles?style=for-the-badge&logo=github&label=REPO%20SIZE&color=0ea5e9" alt="Tamanho do repositório" />
</p>

<p>
  <a href="https://github.com/LourenzoARC/dotfiles">
    <img src="https://skillicons.dev/icons?i=arch,linux,neovim,python,git,github&theme=dark" alt="Ícones das tecnologias" />
  </a>
</p>

</div>

## ✦ Sobre o projeto

Este repositório reúne minhas configurações pessoais para um desktop **Arch Linux** com **Hyprland** e **Caelestia**. Aqui ficam os dotfiles, scripts auxiliares, ajustes visuais e minha coleção de wallpapers.

> Um ambiente Linux personalizado, com foco em estética, produtividade e praticidade.

## 🧰 Stack e ferramentas

| Área | Ferramenta |
|:--|:--|
| Sistema operacional | **Arch Linux** |
| Kernel | **CachyOS** (BORE / LTO) |
| Gerenciador de janelas | **Hyprland** |
| Shell desktop | **Caelestia** |
| Terminal | **Kitty** |
| Shell | **Fish** |
| Editor | **Neovim** |
| Barra de status | **Waybar** |
| Lançador | **Rofi** |
| Informações do sistema | **Fastfetch** |
| Monitor de recursos | **Btop** |

## 🖥️ Reproduzir meu Arch Linux em outro computador

A ideia deste repositório é registrar o estado real do meu computador principal e permitir recriar o ambiente em outro Arch Linux. O fluxo tem duas etapas: sincronizar a máquina original e depois executar o bootstrap na máquina nova.

### 1. No meu computador atual — sincronizar configs e wallpapers

Execute no Arch que já está personalizado:

\`\`\`bash
sudo pacman -S --needed --noconfirm curl git
curl -fsSL https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/tools/sync-current-arch.sh -o /tmp/dotfiles-sync.sh
bash /tmp/dotfiles-sync.sh
\`\`\`

O sincronizador:
- captura as configurações atuais do Hyprland, Fish, Kitty, Fastfetch, Btop e outros diretórios selecionados em \`~/.config\`;
- exporta o \`shell.json\` do Caelestia e copia as imagens usadas pelo logo do Tadashi e pelas telas de notificação para assets portáveis;
- captura os utilitários Python instalados do Caelestia e apenas os QMLs locais que diferem dos arquivos do pacote instalado;
- registra pacotes oficiais/AUR explicitamente instalados, extensões do VS Code e aplicativos Flatpak;
- separa kernel, microcode, GPU e pacotes CachyOS para revisão manual;
- pergunta qual pasta contém wallpapers adicionais, atualiza a galeria e mostra o resumo antes de criar commit e enviar.

**Atenção:** quando o sincronizador perguntar a pasta de wallpapers, informe o caminho absoluto da pasta que contém suas imagens. Pressione Enter para manter os wallpapers que já estão no GitHub. Os 65 wallpapers que já estavam no catálogo continuam preservados. O envio exige que o Git esteja configurado e autenticado para fazer push.

### 2. No computador novo — instalar tudo com um comando

Em uma instalação nova de Arch Linux ou derivado, cole:

\`\`\`bash
sudo pacman -S --needed --noconfirm curl git && curl -fsSL https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/bootstrap.sh -o /tmp/dotfiles-bootstrap.sh && bash /tmp/dotfiles-bootstrap.sh
\`\`\`

O bootstrap clona o repositório e executa o instalador. Ele instala os pacotes do snapshot, aplica os dotfiles com backup das configurações existentes, instala os ícones personalizados e copia os wallpapers para \`~/Pictures/Wallpapers/Dotfiles\`.

### Modos de instalação

Depois de clonar o repositório, também é possível escolher o que aplicar:

\`\`\`bash
cd ~/dotfiles
bash install.sh --configs-only
bash install.sh --packages-only
\`\`\`

Para incluir também a lista separada de hardware, use \`bash install.sh --full --include-hardware\` somente depois de conferir os pacotes de GPU/kernel para o computador de destino.

### O que não é automatizado

- Kernel, microcode, drivers de GPU e pacotes específicos de hardware ficam separados para revisão.
- Repositórios CachyOS, bootloader, firmware e firewall não são alterados pelo instalador.
- Os ajustes QML do player e os utilitários Python do Caelestia só são aplicados quando as versões instaladas correspondem ao snapshot da máquina original.
- Configurações existentes são copiadas para \`~/.local/state/dotfiles-backup/\` antes da aplicação.

O snapshot precisa ser atualizado no computador principal antes de instalar em outra máquina. O instalador bloqueia a instalação completa quando não encontra esse registro, para evitar usar listas de pacotes antigas.

## 📁 Estrutura do repositório

| Caminho | Conteúdo |
|:--|:--|
| \`config/hypr/\` | Hyprland e configurações de janelas |
| \`config/fish/\` | Fish Shell, aliases e funções |
| \`config/kitty/\` | Terminal Kitty |
| \`config/fastfetch/\` | Perfil e artes do Fastfetch |
| \`config/btop/\` | Tema e configurações do Btop |
| \`config/caelestia/\` | Preferências, assets e utilitários do Caelestia |
| \`config/quickshell/overrides/\` | QML personalizado, aplicado somente em versões compatíveis |
| \`config/waybar/\`, \`config/rofi/\`, \`config/nvim/\` | Personalizações desses aplicativos, quando presentes no PC de origem |
| \`.local/share/icons/hicolor/\` | Ícones personalizados do usuário |
| \`wallpapers/static/\` | Wallpapers versionados e catálogo do README |
| \`packages/\` | Listas separadas de Flatpak, hardware e CachyOS |
| \`system/source-profile.txt\` | Snapshot de versões e origem do ambiente |
| \`tools/sync-current-arch.sh\` | Captura configs atuais, pacotes e wallpapers |
| \`bootstrap.sh\` | Entrada de instalação em um comando |
| \`install.sh\` | Instalador com backups e modos seletivos |
| \`update_catalog.py\` | Atualizador automático da galeria |
| \`pacotes-arch.txt\` / \`pacotes-aur.txt\` | Pacotes explícitos da máquina principal |
| \`vscode-extensions.txt\` | Extensões do VS Code |

## 🎨 Personalizar imagens e tema do Caelestia

O sincronizador exporta o \`~/.config/caelestia/shell.json\` atual e copia para o repositório as imagens referenciadas por \`general.logo\` e \`paths\`. Assim, o logo do Tadashi e as imagens de bloqueio/notificação não dependem de caminhos específicos como \`/usr/lib/pythonX.Y/site-packages\`.

No computador de destino, os caminhos portáveis são convertidos para o diretório home do novo usuário. Para editar depois da instalação:

\`\`\`bash
nano ~/.config/caelestia/shell.json
\`\`\`

Faça backup antes de qualquer edição manual:

\`\`\`bash
cp ~/.config/caelestia/shell.json ~/.config/caelestia/shell.json.bak
\`\`\`

Para escolher um wallpaper da coleção instalada e ativar o esquema dinâmico do Caelestia:

\`\`\`bash
caelestia wallpaper -f "$HOME/Pictures/Wallpapers/Dotfiles/NOME_DA_IMAGEM"
caelestia scheme set -n dynamic
\`\`\`

Não substitua o arquivo inteiro com um JSON reduzido: preserve suas seções \`general\`, \`paths\` e demais preferências personalizadas.


---

## 🖼️ Wallpaper Catalog

Clique em qualquer miniatura para abrir em tamanho real e baixar:

<!-- WALLPAPER_CATALOG_START -->
<div align="center">
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/olorebah.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/olorebah.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eye.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eye.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/cbd0145b-9ee0-44eb-ae0e-5814db3681c9_upscaled.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/cbd0145b-9ee0-44eb-ae0e-5814db3681c9_upscaled.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/Design%20sem%20nome.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1369866.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1369866.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/putz%5B.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/putz%5B.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1095258.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1095258.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/781636.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/781636.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1293921.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1293921.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405994.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405994.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/723775.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/723775.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/plane.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/plane.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/oteste1.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/oteste1.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732939.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732939.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ababa%20%281%29%20%28C%C3%B3pia%29.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ababa%20%281%29%20%28C%C3%B3pia%29.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/anime_girl.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/anime_girl.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/dmkse09-b739a814-5811-4a93-a900-7d61597bc129%281%29%281%29%20%281%29.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/dmkse09-b739a814-5811-4a93-a900-7d61597bc129%281%29%281%29%20%281%29.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1059447.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1059447.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/By_discord.ggWallpapers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/By_discord.ggWallpapers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image0%20%283%29.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/image0%20%283%29.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/690686.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/690686.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/335857.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/335857.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/justice.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/justice.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/brave.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/brave.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/park.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/park.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420278.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420278.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594251-lie-to-me-wallpapers.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594251-lie-to-me-wallpapers.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1287023.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1287023.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/train_stop_underwater.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/train_stop_underwater.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/blue-girl-among-flowers.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/blue-girl-among-flowers.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420281.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420281.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/person.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/person.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420274.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420274.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/thumb-1920-841345.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/thumb-1920-841345.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/994928.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/994928.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/ByDiscord.ggWallpapers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/my-neighbor-totoro-sunflowers.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/my-neighbor-totoro-sunflowers.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1406260.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1406260.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856995.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856995.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405791.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1405791.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856964.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856964.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856975.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856975.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856993.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856993.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732891.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/732891.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1002335410.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1002335410.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-08-08%20at%2011.50.43.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-08-08%20at%2011.50.43.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856984.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856984.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/space_girl.webp" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/space_girl.webp" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1356810.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/1356810.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594381-lie-to-me-wallpapers.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp7594381-lie-to-me-wallpapers.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420275.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/420275.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eat-sleep-code-1920x1080-16019.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/eat-sleep-code-1920x1080-16019.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1857007.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1857007.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/991984.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/991984.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-03-02%20at%2012.38.30.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/WhatsApp%20Image%202026-03-02%20at%2012.38.30.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashib.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashib.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/961688.png" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/961688.png" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a4801e8a7696debe1b70ba2beaa5a03b.0000000.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a4801e8a7696debe1b70ba2beaa5a03b.0000000.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/26ef46a3f94f09ff5ff2837e75bb1d16.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/26ef46a3f94f09ff5ff2837e75bb1d16.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856985.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/wp1856985.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a5cb1eae54f9b659d511a341b555f6a8.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/a5cb1eae54f9b659d511a341b555f6a8.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/456baa72970c272169f0b4a5bbb152fd.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/456baa72970c272169f0b4a5bbb152fd.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/123.jpg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/123.jpg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
<a href="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashibd.jpeg" target="_blank"><img src="https://raw.githubusercontent.com/LourenzoARC/dotfiles/main/wallpapers/static/tadashibd.jpeg" width="200px" style="border-radius: 8px; margin: 6px;" /></a>
</div>
<!-- WALLPAPER_CATALOG_END -->
