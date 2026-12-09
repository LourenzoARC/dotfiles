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

## 🚀 Instalação e uso

### Opção 1 — Aplicar configurações

Para quem já possui o ambiente base instalado e deseja copiar as configurações e utilitários:

```bash
git clone https://github.com/LourenzoARC/dotfiles.git ~/dotfiles
cd ~/dotfiles
mkdir -p ~/.config
cp -rf config/* ~/.config/
sudo cp -rf config/caelestia/utils/* /usr/lib/python3.14/site-packages/caelestia/utils/
```

**Observação:** o caminho `site-packages` acima corresponde à instalação Python 3.14 usada neste setup. Em outra versão do Python, confira o caminho do pacote Caelestia antes de executar a última linha.

### Opção 2 — Instalação completa

Para clonar e executar a instalação automatizada:

```bash
git clone https://github.com/LourenzoARC/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

> Revise o `install.sh` antes de executar. A instalação completa pode alterar pacotes e configurações do sistema.

## 📁 Estrutura do repositório

| Caminho | Conteúdo |
|:--|:--|
| `config/hypr/` | Configurações e gerenciamento do Hyprland |
| `config/fish/` | Shell Fish e plugins |
| `config/nvim/` | Configuração do Neovim |
| `config/kitty/` | Terminal Kitty |
| `config/waybar/` | Barra de status |
| `config/rofi/` | Lançador de aplicativos |
| `config/fastfetch/` | Perfil do Fastfetch |
| `config/btop/` | Tema e configurações do Btop |
| `config/caelestia/utils/` | Utilitários e customizações Python |
| `wallpapers/static/` | Coleção de wallpapers |
| `assets/` | Recursos visuais do repositório |
| `system/` | Arquivos e ajustes do sistema |
| `install.sh` | Instalador do ambiente |
| `update_catalog.py` | Atualização do catálogo de wallpapers |
| `pacotes-arch.txt` / `pacotes-aur.txt` | Lista de pacotes |
| `vscode-extensions.txt` | Extensões do VS Code |

## 🎨 Personalizar imagens do Caelestia

Edite o arquivo de configuração:

```bash
nano ~/.config/caelestia/shell.json
```

Exemplo de configuração para manter a transparência desativada e usar imagens próprias:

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

Faça um backup antes de modificar:

```bash
cp ~/.config/caelestia/shell.json ~/.config/caelestia/shell.json.bak
```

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
