# Project-Setup-Features für belegerfassung

## Archetyp

**C — Java-Spring-Web mit DB**

Herleitung: Die Spec verlangt explizit Backend in **Java/Spring** und Frontend in **React**, mit
persistenter Speicherung von Belegen, Positionen, Zuordnungen und Prüfstatus.
Das ist eine Spring-Boot-Web-Anwendung mit relationaler Datenbank → Archetyp C (Entscheidungsbaum
Schritt 2: „Java? Mit Web/DB → C").
Archetyp F (Textanalyse) scheidet aus, weil hier ausführbarer Produktivcode entsteht, kein Dokument.

## Hinweis: Blueprint-Lücke (Sonderfall nach CLAUDE.md)

Der Blueprint hat aktuell **nur für Archetyp F** ausgearbeitete Features mit Snippets
(`authoring-environment`, `document-conversion`, `web-research`).
Für **Archetyp C** sind die Archetyp-Defaults in
[`catalog/project-archetypes.md`](../claude-project-blueprint/catalog/project-archetypes.md)
noch `TBD`, und die projektübergreifenden **Fundament-Features** sind noch nicht angelegt.

Folge: Schritt 6 („Umsetzung") kann derzeit **kein Skelett aus Blueprint-Snippets erzeugen**, weil
es für C keine gibt.
Gemäß Sonderfall-Regel werden hier **Defaults vorgeschlagen und begründet dokumentiert**.
Das tatsächliche Anlegen der C-Features im Blueprint ist eine **getrennte Wartungsaufgabe**, nicht
Teil dieses Generator-Laufs.

Die unten mit `[ ]` markierten Einträge sind daher **Vorschläge**, noch nicht durch Snippets
hinterlegt. Sie bedürfen deiner Review (Schritt 5).

## Review-Entscheidung (Schritt 5)

- **Umfang dieses Laufs:** nur Blueprint-Artefakte (Repo, Spec, Dokumente, diese Feature-Auswahl).
  **Kein Code-Skelett** in diesem Lauf — alle vorgeschlagenen C-Features bleiben `[ ]`.
  Skelett und die zugehörigen C-Features im Blueprint werden separat als Wartungsaufgabe nachgezogen.
- **Datenbank:** PostgreSQL 16 (statt Blueprint-Default MariaDB 11).
- **Authentifizierung/Autorisierung:** Keycloak (OIDC), im DevContainer realisiert. Löst den
  offenen SPEC-Punkt „Authentifizierung/Autorisierung sind im Setup zu entscheiden" (siehe
  Nachtrag „Keycloak ergänzt").
- **Git-Remote:** `github-ralpheng` (siehe unten).

## Features

### Pflicht (Fundament — projektübergreifend, im Blueprint noch nicht als Feature angelegt)

- [X] devcontainer-foundation — DevContainer (compose-basiert, Service `app`), siehe DevContainer-Regel in `rules.md`. **Hand-gerollt nach Goldstandard** (siehe Nachtrag).
- [X] claude-state-persistence — Host-Mount für persistenten `.claude`-State (per-Projekt-Pfad, siehe Nachtrag)
- [X] claude-code-runtime — Claude Code samt Laufzeit im Container (`post-create.sh` installiert Claude Code + Marktplätze)
- [X] git-integration — Git im Container: SSH-/gitconfig-Mounts, `safe.directory`, git-delta, globales gitignore (`post_install.py`)
- [ ] repo-hygiene — `.gitignore`, `.editorconfig`, Standard-Repo-Konventionen (Repo-`.gitignore` fehlt noch)
- [ ] project-instructions — `CLAUDE.md` im Zielprojekt

### Stack-Default (Java) — vorgeschlagen, noch nicht im Blueprint

- [ ] spring-boot-maven — Spring-Boot-Grundgerüst mit Maven-Wrapper (`mvnw`), Java 21
  Begründung: Stack-Vorgabe „Java/Spring"; Maven statt Gradle ist Pflicht laut `rules.md`.

### Stack-Default (Node) — vorgeschlagen, noch nicht im Blueprint

- [ ] react-frontend — React-App (Node 22), getrenntes Frontend-Modul
  Begründung: Stack-Vorgabe „React".

### Archetyp-Default (Java-Spring-Web mit DB) — vorgeschlagen, noch nicht im Blueprint

- [X] db-service — relationale DB als docker-compose-Service. **PostgreSQL 16** (im DevContainer realisiert).
  Begründung: Alt-System nutzte SQL Server; im Review wurde PostgreSQL 16 gewählt (statt
  Blueprint-Default MariaDB 11), passend zu strengen Constraints und Decimal-Buchhaltung.
- [ ] spring-data-jpa — JPA-Persistenz für das Beleg-Domänenmodell (App-Code, noch offen)
- [ ] db-migrations — versionierte Schema-Migrationen (Flyway) (App-Code, noch offen)
- [X] keycloak-auth — Keycloak als OIDC-Provider (docker-compose-Service, im DevContainer realisiert).
  Begründung: Die SPEC ließ Authentifizierung/Autorisierung offen; der mehrstufige Prüf-/Freigabe-Workflow
  (Vier-Augen-Prinzip) braucht Rollen/Benutzer. Keycloak liefert OIDC für die React-SPA und JWT-Validierung
  für den Spring-Resource-Server. Kein Blueprint-Snippet vorhanden → hand-gerollt nach Internet-Recherche
  (Sonderfall, siehe Nachtrag „Keycloak ergänzt").
- [X] mailpit — lokaler SMTP-Test-Server für die Prüfer-Benachrichtigungen (im DevContainer realisiert)
- [ ] file-storage — Ablage/Verarbeitung der PDF/PNG-Belegdateien (App-Code, noch offen)
- [ ] pdf-to-image — PDF→PNG-Konvertierung für die Belegvorschau (Alt-System: PdfConverter) (App-Code, noch offen)

### Opt-in, aktiviert

- (keine — die definierten Opt-in-Features gehören zu Archetyp F und passen fachlich nicht)

### Opt-in, weiter verfügbar

- [ ] authoring-environment — VSCode-Autoren-Workspace (Archetyp F; für C untypisch)
- [ ] document-conversion — Claude-Dokumenten-Skills Word/PDF/PPTX/XLSX (Archetyp F)
- [ ] web-research — `browser-use`-Web-Recherche (Archetyp F)

## Versionsbindungen

Auszug aus [`catalog/toolchains.md`](../claude-project-blueprint/catalog/toolchains.md), relevant für die vorgeschlagenen Features:

- Java 21 (LTS) via SDK-Man, Build mit Maven 3.9.9 + `mvnw` (nie Gradle).
- Node.js 22 (LTS) via fnm (React-Frontend).
- PostgreSQL 16 als docker-compose-Service (im Review entschieden; statt Blueprint-Default MariaDB 11).
- Mailpit latest als docker-compose-Service.
- Keycloak 26.6.3 als docker-compose-Service (Dev-Modus mit Realm-Import; im Blueprint/`toolchains.md`
  noch nicht gepinnt — Version per Internet-Recherche am 2026-06-17 als aktueller Stable bestimmt).
- Claude-Plugin-Marktplätze: `anthropics/skills`, `trailofbits/skills`.

## Git-Remote

`github-ralpheng` → `git@github.com:RalphEng/belegerfassung.git`
(persönlich/produktiv auf GitHub; kein Push durch den Generator — nur konfiguriert.)

## Nachtrag: DevContainer-Konfiguration ergänzt

Auf Nachfrage wurde die fehlende DevContainer-Konfiguration unter `.devcontainer/` ergänzt
(`devcontainer.json`, `docker-compose.yml`, `Dockerfile`, `post-create.sh`, `post_install.py`,
`.zshrc`).
Da der Blueprint für Archetyp C keine Snippets hat, wurde sie **an den Goldstandard-Projekten
orientiert** statt aus dem Blueprint gezogen:

- Basis: `peacock-mngt-tool` (Java-Web + DB + Spring-Boot, .claude-Auslagerung, Node via fnm).
- Postgres-Service + `pg_isready`-Healthcheck: `experiment-gsd-zbau`.
- `post-create.sh`/`post_install.py`-Muster: `peacock-mngt-tool` / `get-shit-done`.

Eckdaten:

- Compose-basiert, Service `app` (siehe DevContainer-Regel in `rules.md`).
- Java 21 + Maven 3.9.9 via `ghcr.io/devcontainers/features/java` (SDKMan-basiert → `JAVA_HOME`
  unter `/usr/local/sdkman/...`).
- Node 22 via fnm (für React/Vite), uv + Python 3.13 (Tooling), ast-grep, git-delta, fzf, netcat.
- Services: `db` (PostgreSQL 16, Healthcheck), `mail` (Mailpit).
- `.claude`-Host-Mount per Projekt: `~/dev/.claude-devcontainers/belegerfassung/.claude`.
- Browser/Playwright/WSLg bewusst **weggelassen** (im Blueprint Opt-in, für C nicht getriggert).
- `post-create.sh` lädt Maven-/npm-Dependencies nur, wenn `backend/`- bzw. `frontend/`-Skelett
  existiert (aktuell geguarded, da noch nicht angelegt).

Offene Hinweise:

- Der gemountete Host-`~/.m2` enthält ggf. einen **Queo-Nexus-Mirror** (`settings.xml`). Für dieses
  Nicht-Queo-Repo (`github-ralpheng`) müssen Maven-Builds ggf. auf Maven Central umgestellt werden
  (gilt auch für eine später generierte `maven-wrapper.properties`).
- DevContainer im echten Bau **verifiziert** (2026-06-17, `devcontainer up`): Image-Build, Features
  und alle Services (app, db, mail) starten sauber.

## Nachtrag: Keycloak ergänzt

Auf Nachfrage wurde ein **Keycloak**-Service als OIDC-Provider in den DevContainer aufgenommen.
Der Blueprint hat dafür kein Snippet (Archetyp-C-Lücke) und es existiert kein lokales Vorbild
(das nds-Setup betreibt keinen eigenen Keycloak) — die Konfiguration wurde daher **per
Internet-Recherche** (offizielle Keycloak-26-Doku + Community-Praxis, 2026-06-17) hand-gerollt,
nicht aus einer lokalen Vorlage kopiert.

Betroffene Dateien: `.devcontainer/docker-compose.yml`, `.devcontainer/devcontainer.json`,
`.devcontainer/post-create.sh`, neu `.devcontainer/keycloak/belegerfassung-realm.json` und
`.devcontainer/keycloak/README.md`.

Eckdaten (Bedien-Details und Test-Benutzer: [`.devcontainer/keycloak/README.md`](.devcontainer/keycloak/README.md)):

- Image `quay.io/keycloak/keycloak:26.6.3`, `start-dev --import-realm`, eingebettete H2 — **kein
  eigener DB-Service** nötig; der Realm wird bei jedem Create aus `belegerfassung-realm.json` geseedet.
- Realm `belegerfassung` mit Domänen-Rollen `erfasser`/`pruefer`/`admin` (Vier-Augen-Prinzip),
  einem public SPA-Client `belegerfassung-frontend` (PKCE S256) und drei Test-Benutzern.
- Admin-Bootstrap über `KC_BOOTSTRAP_ADMIN_USERNAME`/`_PASSWORD` (ab Keycloak 26; alte
  `KEYCLOAK_ADMIN*` sind deprecated).
- **Doppelter Host (DevContainer):** Browser → `localhost:8081`, Backend → `keycloak:8081`.
  Gelöst über `KC_HOSTNAME=http://localhost:8081` (fixer Issuer) + `KC_HOSTNAME_BACKCHANNEL_DYNAMIC=true`
  (interne JWKS-URLs). Container-Port 8081 statt 8080, damit der VS-Code-Port-Forward kollisionsfrei
  neben Spring Boot (8080) liegt.
- App-Verdrahtung: `depends_on` (service_started), `forwardPorts`/`portsAttributes` für 8081,
  Env-Variablen `OIDC_ISSUER_URI`/`OIDC_JWK_SET_URI`/`KEYCLOAK_*`/`VITE_KEYCLOAK_*`,
  Health-Wait in `post-create.sh` (`http://keycloak:9000/health/ready`).

Offene Hinweise:

- Keine eigene Compose-`healthcheck`-Direktive für Keycloak: das optimierte Image (ubi-micro) hat
  keine Shell für `CMD-SHELL`; die Bereitschaft wird stattdessen vom App-Container aus gepollt.
- Spring-Resource-Server muss `jwk-set-uri` (intern) + expliziten Issuer-Validator nutzen, **nicht**
  `issuer-uri` (Auto-Discovery scheitert am im Container nicht erreichbaren `localhost:8081`) — Beispiel
  in der Keycloak-README. App-Code dafür existiert noch nicht (Skelett offen).
- Keycloak 26.6.3 ist im Blueprint/`catalog/toolchains.md` noch **nicht gepinnt**; ein wiederverwendbares
  Blueprint-Feature `keycloak-auth` anzulegen, bleibt eine **getrennte Wartungsaufgabe**.
- DevContainer mit Keycloak im echten Bau **verifiziert** (2026-06-17, `devcontainer up`):
  Realm-Import, Health `UP`, OIDC-Discovery mit fixem Issuer `localhost:8081` + interner JWKS
  über `keycloak:8081`, Token-Ausstellung für Test-User `erfasser` inkl. Realm-Rolle.
