#!/usr/bin/env bash
# Interactive Caelestia Material 3 Rofi cheatsheet for i3wm + Caelestia shortcuts.

set -u

cat <<'EOF' | rofi -dmenu -i -no-custom -markup-rows -p "✦ Atalhos Caelestia + i3" -theme ~/.config/rofi/keybindings.rasi >/dev/null 2>&1
<span foreground="#D8C8E6"><b>[APLICATIVOS (CAELESTIA + i3)]</b></span>
  <b>Super + T / Super + Enter</b>       Abrir terminal (Kitty)
  <b>Super + M</b>                       Abrir / esconder Spotify (Tela fantasma)
  <b>Super + W</b>                       Abrir navegador (Firefox)
  <b>Super + C</b>                       Abrir editor (VS Code)
  <b>Super + E</b>                       Abrir gerenciador de arquivos (Nautilus)
  <b>Ctrl + Alt + V</b>                  Configurações de áudio
  <b>Ctrl + Shift + Esc</b>              Monitor do sistema
  <b>Super + Z</b>                       Launcher de aplicativos (Rofi Caelestia)
  <b>Super + O</b>                       Navegador rápido de arquivos (Rofi)
  <b>Alt + Tab / Super + Tab</b>         Alternar janelas abertas (Rofi)
  <b>Super + F1 / Super + ?</b>          Abrir esta lista de atalhos

<span foreground="#D8C8E6"><b>[SHELL, DASHBOARD, WALLPAPERS, BLOQUEIO &amp; SESSÃO (CAELESTIA)]</b></span>
  <b>Super + N / Super + Shift + D</b>   Central de controle / Dashboard Caelestia
  <b>Super + Shift + W</b>               Galeria visual de Wallpapers + tema dinâmico
  <b>Super + Alt + W</b>                 Wallpaper aleatório + tema dinâmico
  <b>Super + K</b>                       Mostrar / ocultar barra superior (Polybar)
  <b>Ctrl + Alt + C</b>                  Limpar todas as notificações (Dunst)
  <b>Super + L</b>                       Bloquear tela (i3lock)
  <b>Super + Shift + L</b>               Bloquear e suspender
  <b>Ctrl + Alt + Del / Super + Del</b>  Menu de energia / sessão (Caelestia)
  <b>Super + Shift + C</b>               Recarregar configuração do i3
  <b>Super + Shift + R</b>               Reiniciar i3 no lugar
  <b>Ctrl + Super + Alt + R</b>          Re-sincronizar tema Caelestia + reiniciar i3
  <b>Super + Shift + E</b>               Sair do i3 (encerrar sessão X11)

<span foreground="#D8C8E6"><b>[JANELAS &amp; LAYOUT (CAELESTIA + i3)]</b></span>
  <b>Super + Q / Super + Shift + Q</b>   Fechar janela em foco
  <b>Super + Setas</b>                   Mudar foco entre janelas
  <b>Super + Shift + Setas</b>           Mover janela de posição
  <b>Super + - / =</b>                   Reduzir / aumentar largura da janela
  <b>Super + Shift + - / =</b>           Reduzir / aumentar altura da janela
  <b>Super + Alt + Setas</b>             Redimensionar janela instantaneamente
  <b>Super + R</b>                       Modo redimensionar contínuo (Enter/Esc sai)
  <b>Super + F / Super + Shift + F</b>   Tela cheia / Tela cheia global
  <b>Super + Alt+Espaço / Shift+Esp</b>  Alternar janela fixa (tiling) ↔ flutuante
  <b>Super + Espaço</b>                  Alternar foco entre janelas fixas e flutuantes
  <b>Super + P</b>                       Fixar janela flutuante em todos workspaces (Pin)
  <b>Super + Alt + \</b>                 Modo Picture-in-Picture (flutuante + fixa)
  <b>Ctrl + Super + \</b>                Centralizar janela flutuante
  <b>Super + Vírgula (,) / Super + U</b> Agrupar em abas (tabbed) / Desagrupar (split)
  <b>Super + H / Super + V</b>           Próxima divisão horizontal / vertical
  <b>Super + Arrastar / Botão Dir.</b>   Mover / redimensionar janela flutuante

<span foreground="#D8C8E6"><b>[WORKSPACES, SCRATCHPAD &amp; MONITORES]</b></span>
  <b>Super + 1..9 / 0</b>                Ir para workspace 1..10
  <b>Super + Shift + 1..9 / 0</b>        Mover janela para workspace (silencioso)
  <b>Super + Alt + 1..9 / 0</b>          Mover janela para workspace e acompanhar
  <b>Super + PgUp/PgDn</b>               Workspace anterior / próximo
  <b>Ctrl + Super + Esq / Dir</b>        Workspace anterior / próximo
  <b>Super + Alt + PgUp/PgDn</b>         Mover janela para workspace anterior / próximo
  <b>Ctrl + Super + Shift + Esq/Dir</b>  Mover janela para workspace anterior / próximo
  <b>Super + S</b>                       Mostrar / ocultar Scratchpad (Special WS)
  <b>Super + Alt + S</b>                 Enviar janela para o Scratchpad
  <b>Ctrl + Super + Cima / Baixo</b>     Mover workspace entre monitores (HDMI / eDP)
  <b>Super + Alt + M</b>                 Reaplicar monitores + wallpaper + Polybar

<span foreground="#D8C8E6"><b>[CAPTURA DE TELA, MÍDIA &amp; HARDWARE]</b></span>
  <b>Super + Shift + S</b>               Print de área → copia pro clipboard e salva
  <b>Print</b>                           Menu completo de screenshot (Rofi)
  <b>Ctrl + Super + Espaço</b>           Play / Pause mídia
  <b>Ctrl + Super + = / -</b>            Próxima faixa / faixa anterior
  <b>Ctrl + Super + BackSpace</b>        Parar mídia
  <b>Super + Shift + M</b>               Silenciar / ativar volume (Mute)
  <b>Teclas de Volume / Brilho</b>       Controlar áudio, microfone e brilho da tela
EOF
