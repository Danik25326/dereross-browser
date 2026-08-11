#!/usr/bin/env bash
# =============================================================================
# Dereross Browser — brand.sh
# Замінює Chrome → Dereross у ресурсах Chromium.
# =============================================================================

set -euo pipefail

BLUE='\033[0;34m'; GREEN='\033[0;32m'; NC='\033[0m'
info()    { echo -e "${BLUE}[DEEOS]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC}  $*"; }

DEEOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROMIUM_SRC="$DEEOS_ROOT/../chromium/src"

[[ -d "$CHROMIUM_SRC" ]] || { echo "Спочатку запусти setup.sh"; exit 1; }

info "Ребрендинг Chrome → Dereross..."

BRAND_FILES=(
  "chrome/app/chromium_strings.grd"
  "chrome/app/generated_resources.grd"
  "chrome/common/chrome_constants.cc"
)

for file in "${BRAND_FILES[@]}"; do
  filepath="$CHROMIUM_SRC/$file"
  if [[ -f "$filepath" ]]; then
    cp "$filepath" "$filepath.deeos-backup"
    sed -i 's/Chromium/Dereross/g; s/Google Chrome/Dereross/g' "$filepath"
    success "Оновлено: $file"
  fi
done

info "Копіюємо іконки DEEOS..."
ICON_DST="$CHROMIUM_SRC/chrome/app/theme/chromium"
mkdir -p "$ICON_DST"

for size in 16 32 128 256; do
  src_icon="$DEEOS_ROOT/resources/icons/deeos_logo_${size}.png"
  if [[ -f "$src_icon" ]]; then
    cp "$src_icon" "$ICON_DST/product_logo_${size}.png"
    success "Іконка ${size}px скопійована"
  else
    info "Іконка ${size}px відсутня — використається стандартна"
  fi
done

success "Ребрендинг завершено!"
