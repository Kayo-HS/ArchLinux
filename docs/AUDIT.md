# Auditoria do Archrice para publicação no GitHub

26/12/2026 · revisão local 530eb9b · parecer para aprovação

**Recomendo adiar a publicação do histórico atual e a instalação pública.** Há localização precisa versionada, um tema de login incompleto no destino e operações sem reversão integral. É possível separar a sessão do usuário, o tema do greeter e a sincronização em três escolhas independentes.

## Escopo e evidências

Auditoria estática dos 122 itens do índice, árvore local, modos, links, arquivos ignorados por categoria, 92 commits alcançáveis e 298 objetos Git de conteúdo distintos. A busca histórica foi por padrões, sem reproduzir valores. Consultei metadados de pacotes locais, a [API pública do AUR](https://aur.archlinux.org/rpc) e os destinos locais relacionados. Nenhum instalador, serviço, greeter ou teste de autenticação foi executado. As versões locais Hyprland 0.57.2 e Quickshell 0.3.2 são referências para testes, sem garantia de versão mínima.

| Área | Conteúdo versionado e função |
|---|---|
| Raiz | README.md, .gitignore, .vscode/settings.json vazio em termos de opções, image.png e Imagem.webp. Sem LICENSE, manifesto de dependências, instalação geral ou testes automatizados |
| hypr/ (9) | Dois pontos de entrada, seis módulos Lua e configuração antiga do Hyprpaper |
| quickshell/ (76) | 66 QML, dois auxiliares Python, sete GIFs e um link. shell.qml reúne a interface. files.qml, lock.qml e kuro-wake.qml têm entradas próprias. Serviços, módulos, popups e widgets compartilham estado |
| scripts/ (14) | Três scripts de sessão e cores, quatro de tema e migração, sete arquivos de sincronização incluindo quatro unidades |
| sddm/ (9) | Main.qml, metadados, tema, cinco widgets e GIF |
| Demais (9) | fastfetch e foot, CSS do YouTube Music, Waybar com três arquivos, CSS do Wofi, zshrc e tema gnzh |
| Fora do índice | 132 arquivos em wallpapers/ e um backup do Hyprland. O clone não recebe esses recursos. A regra *.backup não cobre toda extensão possível de backup |

## P0 · antes da publicação ou da ativação do login

1. **Localização e identidade.** quickshell/services/WeatherService.qml, linhas 12–13, contém coordenadas precisas utilizadas na consulta ao Open-Meteo. Há ocorrências no histórico. Remover também comentários identificadores, iniciar clima desativado e aceitar localização aproximada por configuração local ignorada. Revisar autoria e e-mail dos commits, URL de clone, nomes de usuário nos caminhos abaixo e capturas. OCR encontrou indicadores genéricos nas duas imagens, insuficientes para confirmar exposição. Substituir por capturas de uma conta de demonstração e revisar metadados.
2. **Histórico e segredos.** Nenhuma correspondência de alta confiança nos padrões de chaves privadas, tokens conhecidos, credenciais em URLs, Bearer e atribuições literais de senha ou segredo. Os campos de senha em QML encaminham entrada para PAM ou SDDM. Não encontrei senha fixa nesses fluxos. A busca não exclui segredos ofuscados, valores em imagens, objetos inacessíveis, cópias remotas ou dados ignorados. Não publicar a árvore local inteira. Preferir uma exportação saneada com histórico público novo, preservando o original privado e a atribuição. Se for indispensável manter o histórico, sanear uma cópia de todas as referências e repetir a varredura. Revogar qualquer credencial confirmada antes de publicar.
3. **Risco de falha no greeter.** sddm/Main.qml:45–49 instancia KuroPrivacy e usa assets/kuro.gif. A lista em scripts/instalar-sddm.py omite widgets/KuroPrivacy.qml e o GIF, criando apenas widgets/. O tipo ausente pode impedir a carga do QML. A prévia copia a árvore toda e mascara a divergência. Bloquear seleção até validar exatamente os arquivos do destino, incluindo recursos e permissões, com greeter Qt 6 em ambiente descartável. Manter uma sessão de recuperação disponível.
4. **Distribuição dos recursos.** O README descreve uso pessoal e educacional. Faltam licença explícita e inventário de autoria e permissões para GIFs, imagens, tema Zsh e CSS. Confirmar origem, atribuições e direitos antes de incluir cada item. Não incorporar os fundos privados como solução para o clone vazio.

## Dependências por componente

Classificação pelo conteúdo executado, importações e atalhos. Oficiais conforme bases locais core, extra e multilib de 18–19/12, sem atualização. AUR confirmado por nome via RPC em 26/12. A existência de uma receita não valida o conteúdo nem a compatibilidade. Os opcionais são relativos ao perfil escolhido. Um import QML ausente pode impedir o carregamento mesmo sem hardware associado.

| Componente | Pacotes oficiais ou interfaces do sistema | AUR e condições |
|---|---|---|
| Sessão Hyprland Lua | hyprland fornece hyprctl, hypridle no início, quickshell fornece qs, bash, coreutils, procps-ng, findutils, grep, sed, systemd e D-Bus | Sem AUR obrigatório para a interface com paleta padrão. Falta definir política de inatividade |
| Quickshell e aparência | qt6-declarative para QtQuick, Controls, Layouts, Shapes, Effects e FolderListModel, ttf-jetbrains-mono-nerd para glifos. Conferir qt6-imageformats para WebP. CPU e memória leem procfs | Testar módulos Quickshell Hyprland, Io, Wayland, Widgets, Pam, Pipewire, Mpris, Notifications, Networking e Bluetooth |
| Áudio, mídia, rede, Bluetooth | pipewire, pipewire-audio para pw-play, wireplumber para wpctl, networkmanager e bluez com respectivos serviços, cliente MPRIS para música | cava opcional com animação alternativa. playerctl para teclas. Não substituir automaticamente o gerenciador de rede |
| Agenda, notificações e clima | libnotify para notify-send, sound-theme-freedesktop e pw-play para sons, curl e rede para clima | Evitar segundo servidor de notificações. Agenda local independente da previsão |
| Launcher e arquivos | python para search.py e archfiles.py, python-gobject e glib2 para Gio, GLib e gio open, xdg-utils para xdg-open alternativo, kitty para abrir terminal | Dolphin é um atalho separado. Testar associações e lixeira |
| Clipboard | wl-clipboard e cliphist para gravar, listar e recuperar, wtype opcional para colar automaticamente | Tornar captura e seleção primária escolhas explícitas |
| Wallpaper e paleta | awww e awww-daemon do pacote awww para imagens, ffmpeg para miniaturas e quadros, imagemagick para o backend padrão do wal | mpvpaper para vídeos, python-pywal fornece wal. python-pywal16 é candidato alternativo a testar isoladamente. O mpvpaper local em /usr/local/bin não pertence a pacote do pacman |
| Atalhos Lua | kitty, dolphin, code, hyprshot, brightnessctl, playerctl, wireplumber. hyprshutdown tem alternativa via hyprctl | google-chrome e youtube-music-for-desktop-bin para os comandos específicos. CSS em themes/ depende da aplicação e de ativação manual |
| Bloqueio e energia | quickshell com PAM, pam e perfil login, Wayland session lock, systemd/logind. Conferir autorização da sessão | Independente do SDDM. Testar sem modificar PAM |
| SDDM opcional | sddm com sddm-greeter-qt6, Qt Quick acima, python, sudo e utilitários básicos. Sincronização acrescenta ffmpeg e systemd com sysusers e gerenciador de usuário | A sincronização requer os dados produzidos por wal. Tema estático aceita padrões |
| Alternativas antigas | waybar, inotify-tools, kitty, pavucontrol, pamixer, wofi, hyprpaper, foot e fastfetch apenas conforme uso | nm-sidebar e overskride-bin nos cliques do Waybar |
| Zsh opcional | zsh, git, zsh-syntax-highlighting e zsh-autosuggestions | oh-my-zsh-git é uma fonte possível. Conferir localização real do framework, plugins git e archlinux, plugins externos e tema gnzh |

Revalidar provedores no momento da distribuição. Não instalar automaticamente todos os itens da tabela. Para AUR, mostrar receita, origem e alternativas antes de qualquer ação. Git é necessário para o fluxo de clone. A lista do README privilegia Foot e Hyprpaper e omite ferramentas chamadas pela sessão real.

## P1 · instalação, portabilidade e privacidade em uso

### Caminhos, links e perfis

- O único link do índice, quickshell/.qmlls.ini, modo 120000, aponta para /run/user/<UID>/quickshell/vfs/<sessão>/.qmlls.ini. Resolvia durante a inspeção, depende da sessão e pode quebrar no próximo login. Remover do índice e ignorar a geração local.
- Fora do repositório, ~/.config/hypr, ~/.config/quickshell, ~/.config/fastfetch e ~/.zshrc são links absolutos para a árvore atual. ~/.config/wofi é diretório real. Foot e Waybar não têm esses destinos locais. O guia com cp -ri pode misturar versões e atingir links existentes. Uma edição no clone já pode afetar a sessão em uso.
- O clone descrito no README usa outro nome de diretório. hypr/autostart.lua, keybinds.lua, scripts/autostart.sh, changewallpaper.sh, update-colors.sh, instalar-sddm.py, kuro-login.py, PowerService.qml, WallpaperService.qml e wal-watcher.sh presumem ~/.config/archrice. O autostart chama qs sem caminho e os atalhos usam IPC. Validar a descoberta de shell.qml e a seleção de instância com o bloqueio e a animação em paralelo. O teste global por pgrep pode suprimir a barra por causa de outro processo qs.
- fastfetch/config.jsonc:5 aponta a um logo externo no diretório pessoal, hypr/hyprpaper.conf:5 a fundos locais e wofi/style.css:1 ao CSS do wal em caminho pessoal. Usar logo interno ou padrão, diretório selecionável e CSS gerado localmente. Separar raiz do projeto, XDG_CONFIG_HOME, XDG_CACHE_HOME, XDG_DATA_HOME e XDG_RUNTIME_DIR. Compatibilizar os caminhos de cache com as unidades systemd.
- hypr/monitors.lua fixa DP-2, 2560×1440 a 164,96 Hz, posição, escala, profundidade e perfil de cor. hypr/input.lua fixa teclado BR/ABNT2, gestos e exemplo de mouse. Prever monitor genérico em modo preferido e perfis locais. Validar teclado antes de bloquear, inclusive caracteres de senha. Relógios de sessão e login usam português brasileiro. Conferir idioma, escala e múltiplas telas.
- hypr/hyprland.conf e hyprland.lua contêm o mesmo controlador Lua com diferença de linhas vazias. Escolher uma entrada compatível com a versão alvo e testar em sessão limpa. Um leitor do formato antigo pode rejeitar Lua. O projeto chama hypridle sem distribuir hypridle.conf. PowerService.finishSleep despacha suspensão sem confirmar bloqueio. Não prometer retorno protegido até validar bloqueio antes da suspensão, falha do locker e retomada em todas as saídas.
- ClipboardService inicia observação do clipboard e seleção primária, mantém miniaturas em ~/.cache/archrice/clip-thumbs e oferece cliphist wipe. Pode registrar conteúdo sensível e apagar histórico compartilhado com outros clientes. Oferecer consentimento, pausa, retenção, armazenamento isolado e limpeza limitada. Preservar ~/.local/share/quickshell-agenda/agenda.json, histórico de música e caches de outros programas na remoção.

### Wallpaper e processos

- wallpapers/ está ignorado. O vídeo de emergência em autostart.sh não vem no clone. Sem cache e sem arquivo válido a barra ainda pode abrir com cores padrão, mas o sincronizador exige imagem e paleta válidas. Oferecer fundo neutro licenciado ou escolha inicial. Criar caches antes da escrita. O sorteio cobre menos formatos que a aplicação direta e usa linhas como delimitador.
- SUPER+SHIFT+W aponta a random_wallpaper.sh inexistente. Usar changewallpaper.sh sem argumento. O backend prefere awww e assume swww se ausente, sem confirmar disponibilidade. Tratar swww como compatibilidade antiga e verificar daemon e cliente. Para vídeo, só retirar o fundo anterior após confirmação de sucesso. Atualizar cache e cores de modo consistente depois do sucesso.
- changewallpaper.sh usa /tmp/wf_<nome>.jpg e AudioVisualizerService.qml usa /tmp/archrice-player-cava.conf. Há risco de colisão, redirecionamento por link e resíduos. Criar temporários privados exclusivos com limpeza. Restringir pgrep, pkill e kill às instâncias iniciadas pelo projeto. O script atual pode encerrar outros fundos do usuário.

## SDDM e único install.sh

**Não há install.sh geral na raiz.** scripts/sddm-sync/install.sh é Bash, modo Git 100644. O chmod do README não alcança esse subdiretório. O script requer usuário comum com sudo e tema já instalado. Não instala a sessão nem ativa o gerenciador gráfico.

| Etapa | Constatação e decisão proposta |
|---|---|
| preview-sddm.py | Prepara cópia temporária, lê paleta e imagem ou miniatura, simula envio e chama greeter em modo de teste por até 15 s. Útil para aparência, sem validar autenticação real |
| instalar-sddm.py | Recusa root, destino ou fragmento preexistente e parte dos conflitos em /etc/sddm.conf. Restaura Main.qml real após preparar a prévia e grava /etc/sddm.conf.d/99-archrice.conf por último. A busca textual por sddm.login não garante carga. Conferir todos os fragmentos e ThemeDir efetivo, corrigir P0, preparar em staging e reverter cópia parcial. Hoje uma falha pode impedir nova tentativa |
| kuro-login.py e kuro-sddm.sh | O primeiro reescreve fontes e autostart por substituição textual. Tratar como migração histórica. O segundo atualiza recursos no tema global e troca Main.qml por renomeação. restore recupera apenas Main.qml.pre-kuro, potencialmente antigo, deixando recursos. Consolidar a lista de arquivos e registrar versão anterior completa |
| install.sh | Usa set -euo pipefail, confere comandos, marcador de tema e destino de theme.conf.user. Instala definição em /etc/sysusers.d, conta archrice-sync, publicador em /usr/local/lib/archrice-sync e unidades em /etc/systemd/system. Copia emissor para ~/.local/lib/archrice-sync e unidades em ~/.config/systemd/user. Ativa socket, testa primeiro envio, cria link e habilita observação. Pode sobrescrever arquivos homônimos e deixar alterações após erro. Validar previamente sudo, barramento de usuário, caches, conflitos e proprietário |
| archrice-wall.path e .service | PathChanged observa ~/.cache/current_wallpaper e ~/.cache/wal/colors.json. Serviço oneshot roda send.py com Python isolado e limite de 90 s. Confere estabilidade, usa FFmpeg local para RGB 1920×1080 e envia 19 cores. Mudanças entre as duas gravações podem combinar estados diferentes. Tratar timeout, cache ausente, falhas repetidas e logs com nomes pessoais |
| archrice-sync.socket e archrice-sync@.service | /run/archrice-sync.sock com modo 0600, UID substituído na instalação, uma conexão e Accept=yes. Publicador sob conta dedicada, sem capacidades, com isolamento de home e sistema, limite de 192 MiB e 25 s. Valida tamanho e cores, alterna dois PNGs e substitui arquivos atomicamente. Preservar separação de privilégios |
| Estado global | Link local confirmado de /usr/share/sddm/themes/archrice/theme.conf.user para /var/lib/archrice-sync/theme.conf.user. Diretório 0755 e arquivos 0644 permitem leitura local dos fundos. O tema estático também pode copiar imagem pessoal. Exigir consentimento para exibição antes do login e definir um único publicador por máquina. Não trocar UID silenciosamente em reinstalações |

**Remoção atual incompleta.** O argumento remove desativa observação e socket, tenta parar o emissor e só remove o link se o destino coincidir. Ignora algumas falhas e deixa unidades, scripts, conta, definição sysusers, PNGs e configuração. O tema estático continua selecionado. A presença de arquivos locais não comprova serviços ativos.

**Reversão proposta.** Registrar existência, tipo, destino de links, conteúdo, permissões, proprietário e estado ativo/habilitado anterior. Parar apenas recursos criados, aguardar publicações em curso, restaurar seleção e links anteriores antes de retirar arquivos, restaurar unidades e recarregar os dois gerenciadores. Conferir alterações posteriores e preservar conflitos. Oferecer limpeza de imagens e conta dedicada apenas quando criadas pela instalação e sem outros usos. Não reiniciar SDDM automaticamente. Documentar recuperação por TTY e testar retorno ao tema anterior.

## P2 · legado e documentação

- Quickshell atende launcher, wallpaper, clipboard e prévia de workspaces por IPC. Waybar, Wofi e Waypaper aparecem em alternativas ou comentários. Hyprpaper não inicia pelo Lua. wal-reload.sh só aparece comentado. Não confundir essas referências com dependências obrigatórias.
- waybar/wal-watcher.sh observa um CSS que o estilo atual não importa, encerra Waybar por nome e deixa uma tentativa de recarga depois de um monitor contínuo com WAYBAR_CONFIG indefinida. Retirar do perfil principal ou corrigir e testar separadamente.
- foot/foot.ini está vazio. Kitty é chamado pelo Hyprland e gerenciador de arquivos. Evitar sobrescrever configuração pessoal com arquivo vazio.
- zsh/zshrc pressupõe ~/.oh-my-zsh e concatena dois exports de PATH sem separação, incluindo ferramentas .NET locais. Corrigir composição, preservar PATH e shell anterior e conferir a descoberta do tema e plugins. Não alterar shell de login como efeito colateral.
- Alinhar nomes Kuro Rice e Archrice, estrutura, comandos e instruções de remoção no README. Separar configurações do editor, migrações, exemplos e arquivos efetivamente instalados.

## Plano sujeito a aprovação

1. Sanear conteúdo e decidir histórico e licenças. Verificar novamente todos os objetos que serão enviados, capturas e metadados de autoria.
2. Preparar perfil mínimo de usuário sem sudo, com seleção explícita dos extras. Exibir plano sem escrita, verificar dependências e conflitos, copiar para diretório versionado e usar links gerenciados apenas após backup. Distinguir links válidos, quebrados e diretórios reais. Registrar operações em manifesto privado e desfazer em ordem inversa. Preservar arquivos modificados e pacotes preexistentes.
3. Oferecer tema SDDM e sincronização em etapas separadas, ambas desativadas inicialmente. Limitar sudo às gravações de sistema revisadas. Validar o tema empacotado antes da seleção e manter opção de retorno sem acesso gráfico.
4. Testar em VM Arch limpa e segunda conta. Cobrir clone fora de ~/.config, espaços no caminho, XDG personalizado, monitor único e múltiplo, teclado diferente, sem AUR, rede, Bluetooth ou wallpapers, com e sem SDDM. Exercitar IPC, mídia, arquivos, PAM, suspensão, greeter e troca de usuário. Simular interrupção após cada gravação privilegiada, reinstalar duas vezes e remover. Comparar arquivos, links e serviços antes e depois.

**Critério de aceite** — instalação repetível sem perda de configurações, sessão utilizável sem extras, login recuperável e reversão comprovada. Estes testes permanecem pendentes para a etapa autorizada de implementação.
