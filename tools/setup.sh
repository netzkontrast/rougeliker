#!/usr/bin/env bash
# Idempotent environment setup for Rougeliker. Safe to run repeatedly:
# every step checks first and only installs what is missing.
#
#   bash tools/setup.sh           # check + install
#   bash tools/setup.sh --check   # check only, exit 1 if something is missing
set -u

CHECK_ONLY=0
[ "${1:-}" = "--check" ] && CHECK_ONLY=1

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
missing=0
ok()   { printf '  \033[32mok\033[0m    %s\n' "$1"; }
todo() { printf '  \033[33mfehlt\033[0m %s\n' "$1"; missing=1; }
fail() { printf '  \033[31mFEHLER\033[0m %s\n' "$1"; missing=1; }

PLUGINS=(
  "game-design@claude-game-studiokit|tielur/claude-game-studiokit"
)

echo "Rougeliker Setup"

# 1. Python 3.10+
if command -v python3 >/dev/null && python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))'; then
  ok "python3 $(python3 -c 'import platform; print(platform.python_version())')"
else
  fail "python3 >= 3.10 fehlt — bitte selbst installieren (z. B. brew install python / apt install python3)"
fi

# 2. Playwright (Python package)
if python3 -c 'import playwright' 2>/dev/null; then
  ok "playwright (python)"
elif [ $CHECK_ONLY = 1 ]; then
  todo "playwright (python)"
else
  echo "  installiere playwright …"
  python3 -m pip install --user playwright 2>/dev/null \
    || python3 -m pip install --user --break-system-packages playwright \
    || fail "pip install playwright fehlgeschlagen"
fi

# 3. Chromium for Playwright
if python3 - <<'PY' 2>/dev/null
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    p.chromium.launch().close()
PY
then
  ok "chromium (playwright)"
elif [ $CHECK_ONLY = 1 ]; then
  todo "chromium (playwright)"
else
  echo "  installiere chromium …"
  python3 -m playwright install chromium || fail "playwright install chromium fehlgeschlagen (Linux: evtl. 'python3 -m playwright install --with-deps chromium' mit sudo)"
fi

# 4. Claude Code plugins declared in .claude/settings.json
if ! command -v claude >/dev/null; then
  todo "claude CLI nicht gefunden — Plugins übersprungen"
else
  installed="$(claude plugin list --json 2>/dev/null || true)"
  for entry in "${PLUGINS[@]}"; do
    id="${entry%%|*}"; repo="${entry##*|}"
    if printf '%s' "$installed" | grep -q "\"$id\""; then
      ok "plugin $id"
    elif [ $CHECK_ONLY = 1 ]; then
      todo "plugin $id"
    else
      echo "  installiere plugin $id …"
      claude plugin marketplace add "$repo" >/dev/null 2>&1 || true   # already added is fine
      (cd "$ROOT" && claude plugin install "$id" --scope project) || fail "plugin $id"
    fi
  done
fi

# 5. Template still passes the smoke test
if [ $missing = 0 ]; then
  if python3 "$ROOT/tools/smoke_test.py" "$ROOT/prototypes/_template" --turns 200 >/tmp/rougeliker-smoke.json 2>&1; then
    ok "smoke test _template"
  else
    fail "smoke test _template — Details: /tmp/rougeliker-smoke.json (ohne Netz: --rot <pfad/zu/rot.min.js>)"
  fi
fi

echo
if [ $missing = 0 ]; then echo "Alles bereit."; else echo "Unvollständig — siehe oben."; fi
exit $missing
