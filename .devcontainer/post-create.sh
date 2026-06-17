#!/usr/bin/env bash
# post-create.sh — läuft einmal nach Container-Build
# Ziel: Claude Code + Marketplaces installieren, Dev-Umgebung konfigurieren,
# Dependencies warm machen. Backend/Frontend sind geguarded, da das
# Projekt-Skelett noch nicht angelegt ist (siehe Project-Setup-Features.md).

set -uo pipefail
cd "$(dirname "$0")/.."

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

echo "[post-create] Fertig."
