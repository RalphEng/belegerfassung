#!/usr/bin/env bash
# post-create.sh — läuft einmal nach Container-Build
# Ziel: Claude Code + Marketplaces installieren, Dev-Umgebung konfigurieren,
# Dependencies warm machen. Backend/Frontend sind geguarded, da das
# Projekt-Skelett noch nicht angelegt ist (siehe Project-Setup-Features.md).

set -uo pipefail
cd "$(dirname "$0")/.."

# Node/fnm in diesem (bash-)Lauf verfügbar machen — die .zshrc wird hier nicht
# gesourced, npm/npx wären sonst nicht im PATH (Frontend/Playwright-Schritte).
export FNM_DIR="$HOME/.fnm"
if [ -d "$FNM_DIR" ]; then
  export PATH="$FNM_DIR:$PATH"
  eval "$(fnm env)" 2>/dev/null || true
fi

echo "[post-create] Claude Code installieren..."
(curl -fsSL https://claude.ai/install.sh | bash) \
  || echo "[post-create] WARNUNG: Claude Code Installation fehlgeschlagen — manuell mit: curl -fsSL https://claude.ai/install.sh | bash" >&2

echo "[post-create] Claude Marketplaces hinzufügen..."
(claude plugin marketplace add anthropics/skills \
  && claude plugin marketplace add trailofbits/skills) \
  || echo "[post-create] WARNUNG: Claude Plugin-Installation fehlgeschlagen" >&2

echo "[post-create] post_install.py (Claude/Tmux/Ownership/Git-Config)..."
uv run --no-project /opt/post_install.py || echo "[post-create] WARNUNG: post_install.py Fehler" >&2

echo "[post-create] Warten auf PostgreSQL..."
for _ in $(seq 1 60); do
  if PGPASSWORD="${DB_PASSWORD:-belegerfassung}" pg_isready -h "${DB_HOST:-db}" -p "${DB_PORT:-5432}" -U "${DB_USER:-belegerfassung}" -d "${DB_NAME:-belegerfassung}" >/dev/null 2>&1; then
    echo "[post-create] PostgreSQL bereit."
    break
  fi
  sleep 2
done

echo "[post-create] Warten auf Keycloak..."
for _ in $(seq 1 60); do
  if curl -fsS "http://${KEYCLOAK_HOST:-keycloak}:9000/health/ready" >/dev/null 2>&1; then
    echo "[post-create] Keycloak bereit (Realm 'belegerfassung' importiert)."
    break
  fi
  sleep 2
done

# Backend (Spring Boot / Maven) — geguarded: Skelett noch nicht vorhanden.
if [ -f backend/mvnw ]; then
  echo "[post-create] Maven-Dependencies vorab laden (backend/)..."
  (cd backend && ./mvnw -B -q dependency:go-offline) \
    || echo "[post-create] WARNUNG: dependency:go-offline Fehler (nicht kritisch)" >&2
elif [ -f mvnw ]; then
  echo "[post-create] Maven-Dependencies vorab laden (Root)..."
  ./mvnw -B -q dependency:go-offline \
    || echo "[post-create] WARNUNG: dependency:go-offline Fehler (nicht kritisch)" >&2
else
  echo "[post-create] kein mvnw — Maven-Schritt übersprungen (Skelett noch nicht angelegt)."
fi

# Frontend (React) — geguarded: Skelett noch nicht vorhanden.
if [ -f frontend/package.json ]; then
  echo "[post-create] npm install (frontend/)..."
  (cd frontend && npm install) || echo "[post-create] WARNUNG: frontend npm install fehlgeschlagen" >&2
else
  echo "[post-create] kein frontend/package.json — npm install übersprungen (Skelett noch nicht angelegt)."
fi

# --- Browser-Laufzeit: Playwright (E2E) + browser-use (Web-Recherche) ---
# System-Libs/Chrome stecken im Dockerfile; hier nur die Browser-Binaries/Tools.
echo "[post-create] Playwright-Browser (chromium) installieren..."
if command -v npx >/dev/null 2>&1; then
  npx -y playwright install chromium \
    || echo "[post-create] WARNUNG: 'playwright install chromium' fehlgeschlagen (ggf. Netz)." >&2
else
  echo "[post-create] npx nicht gefunden — Playwright-Browser übersprungen (fnm/Node prüfen)." >&2
fi

# E2E-Tests (Playwright) — geguarded: Skelett noch nicht vorhanden.
if [ -f e2e-tests/package.json ]; then
  echo "[post-create] npm install (e2e-tests/)..."
  (cd e2e-tests && npm install) || echo "[post-create] WARNUNG: e2e-tests npm install fehlgeschlagen" >&2
else
  echo "[post-create] kein e2e-tests/package.json — npm install übersprungen (Skelett noch nicht angelegt)."
fi

echo "[post-create] browser-use installieren (uv tool) + eigenen Browser laden..."
uv tool install "browser-use>=0.12.9" \
  || echo "[post-create] WARNUNG: browser-use-Installation fehlgeschlagen — manuell: uv tool install browser-use" >&2
# Lädt browser-use's eigenen Chromium (eigene Version, getrennt von Playwright).
# browser-use ruft dafür intern `uvx` auf — daher wird uvx im Dockerfile mitkopiert.
browser-use install \
  || echo "[post-create] WARNUNG: 'browser-use install' (Browser-Download) übersprungen — vor der ersten Web-Recherche nachholen." >&2

echo "[post-create] Fertig."
