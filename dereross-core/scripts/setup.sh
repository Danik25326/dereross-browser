#!/usr/bin/env bash
# =============================================================================
# Dereross Browser — setup.sh
# Клонує Chromium, встановлює depot_tools, готує середовище.
#
# Використання:
#   ./scripts/setup.sh
#   ./scripts/setup.sh --skip-sync
# =============================================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; NC='\033[0m'

info()    { echo -e "${BLUE}[DEEOS]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC}  $*"; }
warn()    { echo -e "${YELLOW}[!!]${NC}  $*"; }
error()   { echo -e "${RED}[ERR]${NC} $*"; exit 1; }

CHROMIUM_VERSION="124.0.6367.82"
DEPOT_TOOLS_DIR="$HOME/.depot_tools"
DEEOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROMIUM_DIR="$DEEOS_ROOT/../chromium"

SKIP_SYNC=false
[[ "${1:-}" == "--skip-sync" ]] && SKIP_SYNC=true

echo ""
echo -e "${BOLD}  Dereross (DEEOS) Browser — налаштування середовища${NC}"
echo -e "  Версія Chromium: ${CHROMIUM_VERSION}"
echo ""

# 1. ОС
info "Перевіряємо ОС..."
OS="$(uname -s)"
case "$OS" in
  Linux)  success "Linux"; PLATFORM="linux" ;;
  Darwin) success "macOS"; PLATFORM="mac" ;;
  *)      error "Windows: запускай setup.bat" ;;
esac

# 2. Залежності
if [[ "$PLATFORM" == "linux" ]]; then
  sudo apt-get update -q
  sudo apt-get install -y -q build-essential clang ninja-build lld \
    pkg-config libgtk-3-dev libnss3-dev libdrm-dev libxkbcommon-dev
fi

# 3. depot_tools
if [[ -d "$DEPOT_TOOLS_DIR" ]]; then
  cd "$DEPOT_TOOLS_DIR" && git pull --quiet
else
  git clone --quiet https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS_DIR"
fi
export PATH="$DEPOT_TOOLS_DIR:$PATH"

SHELL_RC="$HOME/.bashrc"
[[ "$SHELL" == *"zsh"* ]] && SHELL_RC="$HOME/.zshrc"
grep -q "depot_tools" "$SHELL_RC" 2>/dev/null || \
  echo "export PATH=\"\$HOME/.depot_tools:\$PATH\"" >> "$SHELL_RC"

# 4. Chromium
if [[ "$SKIP_SYNC" != true ]]; then
  mkdir -p "$CHROMIUM_DIR" && cd "$CHROMIUM_DIR"
  [[ ! -f ".gclient" ]] && fetch --nohooks chromium
  cd src
  git fetch --tags --quiet
  git checkout "refs/tags/$CHROMIUM_VERSION" -b "deeos-base-$CHROMIUM_VERSION" 2>/dev/null || true
  gclient sync --with_branch_heads --with_tags -D
  gclient runhooks
fi

# 5. Симлінк коду
CHROMIUM_SRC="$CHROMIUM_DIR/src"
DEEOS_VENDOR="$CHROMIUM_SRC/deeos"
[[ ! -L "$DEEOS_VENDOR" ]] && ln -sf "$DEEOS_ROOT/src" "$DEEOS_VENDOR"

# 6. Конфіг білду
mkdir -p "$CHROMIUM_SRC/out/DEEOS_Debug"
cat > "$CHROMIUM_SRC/out/DEEOS_Debug/args.gn" << 'GN_EOF'
is_debug = true
is_component_build = true
symbol_level = 1
enable_nacl = false
chrome_pgo_phase = 0
is_official_build = false
deeos_enable_ai_engine = true
deeos_enable_shield = true
deeos_enable_edu_workspace = true
GN_EOF

cd "$CHROMIUM_SRC" && gn gen out/DEEOS_Debug
success "Готово!"
echo -e "  Наступний крок: ${BLUE}./scripts/build.sh debug${NC}"
