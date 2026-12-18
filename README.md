<div align="center">

# 🌙 Kuro Rice

Meu ambiente pessoal de Arch Linux com Hyprland e Quickshell.

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-00B4D8?style=for-the-badge&logo=hyprland&logoColor=white)
![Quickshell](https://img.shields.io/badge/Quickshell-7AA2F7?style=for-the-badge&logo=qt&logoColor=white)
![Lua](https://img.shields.io/badge/Lua-2C2D72?style=for-the-badge&logo=lua&logoColor=white)

</div>

## 🖼️ Preview

![Kuro Rice](./Imagem.webp)

## ✨ Sobre

Kuro Rice é meu setup pessoal para Arch Linux, desenvolvido com
Hyprland e uma interface personalizada em Quickshell utilizando QML.

O projeto busca manter uma experiência minimalista, funcional,
modular e altamente personalizável.

## 🧩 Componentes

| Categoria | Aplicação |
| :--- | :--- |
| Sistema operacional | Arch Linux |
| Compositor | Hyprland |
| Desktop Shell | Quickshell |
| Barra | Quickshell / Waybar |
| Launcher | Quickshell / Wofi |
| Terminal | Foot |
| Shell | Zsh |
| Tema do Zsh | gnzh |
| Informações do sistema | Fastfetch |
| Wallpaper | Hyprpaper |
| Tema do YouTube Music | Tokyo Night |

## 🚀 Funcionalidades

### Quickshell

- Barra personalizada
- Launcher de aplicativos
- Seletor de wallpapers
- Gerenciamento de workspaces
- Central de notificações
- Controle de volume
- Controle de reprodução de música
- Visualizador de áudio
- Monitoramento de CPU e memória
- Monitoramento de bateria
- Gerenciamento de rede e Bluetooth
- Relógio e calendário
- Serviço de previsão do tempo
- Serviço de agenda
- Sistema de temas

### Hyprland

- Configuração modular em Lua
- Personalização de aparência
- Configuração de monitores
- Gerenciamento de dispositivos de entrada
- Atalhos personalizados
- Inicialização automática de aplicações

## 📂 Estrutura do projeto

```text
ArchRice/
├── fastfetch/
│   └── config.jsonc
├── foot/
│   └── foot.ini
├── hypr/
│   ├── appearance.lua
│   ├── autostart.lua
│   ├── general.lua
│   ├── hyprland.conf
│   ├── hyprland.conf.backup
│   ├── hyprland.lua
│   ├── hyprpaper.conf
│   ├── input.lua
│   ├── keybinds.lua
│   └── monitors.lua
├── quickshell/
│   ├── modules/
│   ├── popups/
│   ├── services/
│   ├── widgets/
│   ├── .qmlls.ini
│   └── shell.qml
├── scripts/
│   ├── autostart.sh
│   ├── changewallpaper.sh
│   └── update-colors.sh
├── themes/
│   └── youtube-music/
│       └── tokyo-night.css
├── wallpapers/
├── waybar/
│   ├── config
│   ├── style.css
│   └── wal-watcher.sh
├── wofi/
│   └── style.css
├── zsh/
│   ├── themes/
│   │   └── gnzh.zsh-theme
│   └── .zshrc
├── .gitignore
├── image.png
└── README.md
```

## 🌌 Quickshell

A interface é desenvolvida em QML e organizada em módulos,
serviços, widgets e popups.

O ponto de entrada é o arquivo [shell.qml](./quickshell/shell.qml).

### Modules

| Módulo | Descrição |
| :--- | :--- |
| `AppLauncher.qml` | Lançador de aplicativos |
| `Bar.qml` | Barra principal |
| `WallpaperPicker.qml` | Seletor de wallpapers |

### Services

| Serviço | Descrição |
| :--- | :--- |
| `AgendaService.qml` | Gerenciamento de agenda |
| `AppLauncherService.qml` | Gerenciamento de aplicativos |
| `AudioVisualizerService.qml` | Visualização de áudio |
| `BluetoothService.qml` | Gerenciamento de Bluetooth |
| `ClockService.qml` | Data e hora |
| `CpuService.qml` | Monitoramento de CPU |
| `MemoryService.qml` | Monitoramento de memória |
| `MusicService.qml` | Reprodução de mídia |
| `NetworkService.qml` | Conectividade de rede |
| `NotificationService.qml` | Gerenciamento de notificações |
| `Theme.qml` | Configuração de temas |
| `VolumeService.qml` | Controle de volume |
| `WallpaperService.qml` | Gerenciamento de wallpapers |
| `WeatherService.qml` | Informações meteorológicas |

### Widgets

```text
widgets/
├── BatteryRing.qml
├── BatteryWidget.qml
├── BluetoothWidget.qml
├── ClockWidget.qml
├── CpuWidget.qml
├── MemoryWidget.qml
├── NetworkWidget.qml
├── NotificationPopups.qml
├── PlayerWidget.qml
├── UsageBar.qml
├── VolumeWidget.qml
└── WorkspaceWidget.qml
```

### Popups

```text
popups/
├── BarPopup.qml
├── BluetoothPopup.qml
├── CalendarPopup.qml
├── CpuPopup.qml
├── MemoryPopup.qml
├── NavButton.qml
├── NetworkPopup.qml
├── PlayerPopup.qml
├── PopupText.qml
├── TimeDigit.qml
├── VolumePopup.qml
└── WorkspacePopup.qml
```

## ⚙️ Configuração do Hyprland

As configurações estão separadas por responsabilidade para
facilitar a manutenção e personalização.

| Arquivo | Responsabilidade |
| :--- | :--- |
| [hyprland.lua](./hypr/hyprland.lua) | Configuração principal em Lua |
| [appearance.lua](./hypr/appearance.lua) | Aparência e efeitos visuais |
| [autostart.lua](./hypr/autostart.lua) | Inicialização de aplicações |
| [general.lua](./hypr/general.lua) | Configurações gerais |
| [input.lua](./hypr/input.lua) | Teclado, mouse e dispositivos de entrada |
| [keybinds.lua](./hypr/keybinds.lua) | Atalhos de teclado |
| [monitors.lua](./hypr/monitors.lua) | Resolução e disposição dos monitores |
| [hyprpaper.conf](./hypr/hyprpaper.conf) | Configuração de wallpapers |

## 📦 Instalação

> [!WARNING]
> Faça um backup dos seus dotfiles antes de aplicar as configurações.
> Alguns caminhos, dispositivos e monitores podem ser específicos
> da minha máquina.

### 1. Clone o repositório

```bash
git clone https://github.com/Kayo-HS/ArchLinux.git
cd ArchLinux
```

### 2. Instale os componentes principais

```bash
sudo pacman -S --needed \
    hyprland \
    hyprpaper \
    quickshell \
    foot \
    fastfetch \
    zsh
```

Para utilizar os componentes alternativos:

```bash
sudo pacman -S --needed waybar wofi
```

Alguns serviços e scripts podem exigir dependências adicionais.

### 3. Copie as configurações

```bash
mkdir -p ~/.config

cp -ri hypr ~/.config/
cp -ri quickshell ~/.config/
cp -ri foot ~/.config/
cp -ri fastfetch ~/.config/
```

Opcionalmente, para Waybar e Wofi:

```bash
cp -ri waybar ~/.config/
cp -ri wofi ~/.config/
```

### 4. Configure os scripts

Torne os scripts executáveis.

```bash
chmod +x scripts/*.sh
```

Verifique os caminhos utilizados pelos scripts e pelas
configurações de inicialização antes de executá-los.

### 5. Inicie o Quickshell

Dentro de uma sessão do Hyprland, execute:

```bash
qs -p ~/.config/quickshell/shell.qml
```

Caso utilize o Quickshell como barra principal, evite iniciar
a Waybar simultaneamente.

## 🎨 Personalização

### Temas

As configurações visuais do Quickshell estão centralizadas em:

```text
quickshell/services/Theme.qml
```

O projeto também inclui um tema personalizado para YouTube Music.

```text
themes/youtube-music/tokyo-night.css
```

### Wallpapers

Os wallpapers não estão incluídos no repositório para reduzir
seu tamanho.

Adicione suas imagens ao diretório `wallpapers/` e ajuste os
caminhos nas configurações do Hyprpaper e do Quickshell.

### Scripts

| Script | Função |
| :--- | :--- |
| `autostart.sh` | Inicialização de aplicações |
| `changewallpaper.sh` | Alteração de wallpaper |
| `update-colors.sh` | Atualização de cores |
| `wal-watcher.sh` | Monitoramento de alterações de cores da Waybar |

## 🔗 Links úteis

- [Arch Linux](https://archlinux.org/)
- [Hyprland](https://hypr.land/)
- [Hyprland Wiki](https://wiki.hypr.land/)
- [Quickshell](https://quickshell.org/)
- [Quickshell Documentation](https://quickshell.org/docs/)
- [Fastfetch](https://github.com/fastfetch-cli/fastfetch)
- [Waybar](https://github.com/Alexays/Waybar)

## 📄 Licença

Projeto destinado ao uso pessoal e educacional.

---

<div align="center">

**🌙 Kuro Rice**

Made with ❤️ and Arch Linux.

</div>