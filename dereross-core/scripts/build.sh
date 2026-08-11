#!/usr/bin/env bash
# =============================================================================
# Dereross Browser — build.sh
#
# Використання:
#   ./scripts/build.sh debug
#   ./scripts/build.sh release
# =============================================================================

set -euo pipefail

BLUE='\033[0;34m'; GREEN='\033[0;32m'; RED='\033[0;31m'; NC='\033[0m'
info()    { echo -e "${BLUE}[DEEOS]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC}  $*"; }
error()   { echo -e "${RED}[ERR]${NC} $*"; exit 1; }

MODE="${1:-debug}"
JOBS="$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)"
DEEOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROMIUM_SRC="$DEEOS_ROOT/../chromium/src"

[[ -d "$CHROMIUM_SRC" ]] || error "Chromium не знайдено. Запусти setup.sh"
export PATH="$HOME/.depot_tools:$PATH"

case "$MODE" in
  debug)
    OUT_DIR="out/DEEOS_Debug"
    info "Debug білд..."
    ;;
  release)
    OUT_DIR="out/DEEOS_Release"
    info "Release білд..."
    mkdir -p "$CHROMIUM_SRC/$OUT_DIR"
    cat > "$CHROMIUM_SRC/$OUT_DIR/args.gn" << 'GN_EOF'
is_debug = false
is_official_build = true
symbol_level = 0
enable_nacl = false
chrome_pgo_phase = 0
deeos_enable_ai_engine = true
deeos_enable_shield = true
GN_EOF
    cd "$CHROMIUM_SRC" && gn gen "$OUT_DIR"
    ;;
  *) error "Використовуй: debug або release" ;;
esac

cd "$CHROMIUM_SRC"
START=$(date +%s)
autoninja -C "$OUT_DIR" chrome -j "$JOBS"
ELAPSED=$(( ($(date +%s) - START) / 60 ))

echo ""
success "Білд завершено за ${ELAPSED} хв!"
echo -e "  Запуск: ${BLUE}$CHROMIUM_SRC/$OUT_DIR/chrome${NC}"
