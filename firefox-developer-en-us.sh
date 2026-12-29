#!/bin/bash
## Bash Script to install automatically Firefox Developer Edition
## By a.torres <https://github.com/atorresbr>

set -u

if [ "$(id -u)" -ne 0 ]; then
  echo -e "\n 🔴 use sudo to run this script \n"
  exit 1
fi

on_yellow='\033[43m'
on_green='\033[42m'
b_black='\033[1;30m'
b_green='\033[1;32m'
green='\033[0;32m'
red='\033[0;31m'
nc='\033[0m'

progress_bar() {
  local label="$1"
  echo -e " 🐧 ${label}"
  sleep 0.4
  echo -ne "${b_green}🟩🟩🟩🟩🟩    (33%)\r"
  sleep 0.4
  echo -ne "🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩    (66%)\r"
  sleep 0.4
  echo -ne "🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩    (100%)\r${nc}\n"
  echo -e " Succes !\n"
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="${SCRIPT_DIR}/installer-firefox-developer"

# 1. Verifica se já existe instalação anterior do Firefox Developer
HAS_OPT=0
HAS_BIN=0
HAS_DESKTOP=0

compgen -G "/opt/firefox-developer*" > /dev/null && HAS_OPT=1
[ -e "/usr/bin/firefox-developer" ] || [ -L "/usr/bin/firefox-developer" ] && HAS_BIN=1
[ -f "/usr/share/applications/firefox-developer.desktop" ] && HAS_DESKTOP=1

if [ "$HAS_OPT" -eq 1 ] || [ "$HAS_BIN" -eq 1 ] || [ "$HAS_DESKTOP" -eq 1 ]; then
  progress_bar "Existing Firefox Developer found. Removing legacy files..."
  [ "$HAS_OPT" -eq 1 ] && rm -rf /opt/firefox-developer*
  [ "$HAS_BIN" -eq 1 ] && rm -f /usr/bin/firefox-developer
  [ "$HAS_DESKTOP" -eq 1 ] && rm -f /usr/share/applications/firefox-developer.desktop
else
  echo -e " 🐧 Clean system detected: skipping legacy removal.\n"
fi

# 2. Prepara diretório temporário de download
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"
progress_bar "Creating download directory: ${WORK_DIR}"

# 3. Baixa o Firefox Developer Edition
echo -e " 🐧 Starting Firefox Developer download..."
wget -q --show-progress \
  "https://download.mozilla.org/?product=firefox-devedition-latest-ssl&os=linux64&lang=en-US" \
  -O "${WORK_DIR}/firefox-dev.tar.xz"

if [ ! -s "${WORK_DIR}/firefox-dev.tar.xz" ]; then
  echo -e " 🔴 Download failed."
  exit 1
fi
echo -e " Succes !\n"

# 4. Extrai em /opt e normaliza o diretório
progress_bar "Extracting Firefox Developer into /opt..."
rm -rf /opt/firefox
tar -xJf "${WORK_DIR}/firefox-dev.tar.xz" -C /opt/

if [ -d /opt/firefox ]; then
  mv /opt/firefox /opt/firefox-developer
elif [ ! -d /opt/firefox-developer ]; then
  echo -e " 🔴 Extracted directory not found in /opt."
  exit 1
fi

# 5. Cria o binário em /usr/bin
ln -sf /opt/firefox-developer/firefox /usr/bin/firefox-developer
progress_bar "Created symlink /usr/bin/firefox-developer"

# 6. Cria atalho .desktop sem conflitar com o Firefox padrão
cat << 'EOF' > /usr/share/applications/firefox-developer.desktop
[Desktop Entry]
Type=Application
Name=Firefox Developer Edition
GenericName=Web Browser
Comment=Navegador Web (Developer)
Exec=/opt/firefox-developer/firefox %U
Icon=/opt/firefox-developer/browser/chrome/icons/default/default128.png
Terminal=false
Categories=Network;WebBrowser;
StartupWMClass=firefox-aurora
EOF

chmod 644 /usr/share/applications/firefox-developer.desktop
if command -v update-desktop-database > /dev/null 2>&1; then
  update-desktop-database /usr/share/applications > /dev/null 2>&1 || true
fi
progress_bar "Created desktop entry /usr/share/applications/firefox-developer.desktop"

# 7. Limpa apenas a pasta temporária do instalador
rm -rf "$WORK_DIR"
echo -e " 🙌 Done! Look for 'Firefox Developer Edition' in your app grid."
echo -e " 😘 Share this script ❗\n"
