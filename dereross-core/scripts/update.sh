#!/usr/bin/env bash
# =============================================================================
# Dereross Browser — update.sh
# Оновлює до нової версії Chromium.
#
# Використання:
#   ./scripts/update.sh 125.0.6422.60
# =============================================================================

set -euo pipefail

BLUE='\033[0;34m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()  { echo -e "${BLUE}[DEEOS]${NC} $*"; }
success(){ echo -e "${GREEN}[OK]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[!!]${NC}  $*"; }
error() { echo -e "${RED}[ERR]${NC} $*"; exit 1; }

NEW_VERSION="${1:-}"
[[ -z "$NEW_VERSION" ]] && error "Вкажи версію: ./scripts/update.sh 125.0.6422.60"

DEEOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROMIUM_SRC="$DEEOS_ROOT/../chromium/src"
export PATH="$HOME/.depot_tools:$PATH"

info "Оновлення до $NEW_VERSION"
warn "Це може зламати патчі DEEOS. Перевір конфлікти після оновлення."

cd "$CHROMIUM_SRC"
git stash push -m "deeos-changes-before-update-$NEW_VERSION"
git fetch --tags
git checkout "refs/tags/$NEW_VERSION" -b "deeos-base-$NEW_VERSION"
gclient sync --with_branch_heads --with_tags -D
git stash pop || warn "Є конфлікти! Вирішуй вручну."
gn gen out/DEEOS_Debug

success "Оновлення до $NEW_VERSION завершено"
