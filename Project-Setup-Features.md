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

## Features

### Pflicht (Fundament — projektübergreifend, im Blueprint noch nicht als Feature angelegt)

- [ ] devcontainer-foundation — DevContainer (compose-basiert, Service `app`), siehe DevContainer-Regel in `rules.md`
- [ ] claude-state-persistence — Host-Mount für persistenten `.claude`-State
- [ ] claude-code-runtime — Claude Code samt Laufzeit im Container
- [ ] git-integration — Git im Container, Identität, SSH
- [ ] repo-hygiene — `.gitignore`, `.editorconfig`, Standard-Repo-Konventionen
- [ ] project-instructions — `CLAUDE.md` im Zielprojekt

### Stack-Default (Java) — vorgeschlagen, noch nicht im Blueprint

- [ ] spring-boot-maven — Spring-Boot-Grundgerüst mit Maven-Wrapper (`mvnw`), Java 21
  Begründung: Stack-Vorgabe „Java/Spring"; Maven statt Gradle ist Pflicht laut `rules.md`.

### Stack-Default (Node) — vorgeschlagen, noch nicht im Blueprint

- [ ] react-frontend — React-App (Node 22), getrenntes Frontend-Modul
  Begründung: Stack-Vorgabe „React".

### Archetyp-Default (Java-Spring-Web mit DB) — vorgeschlagen, noch nicht im Blueprint

- [ ] db-service — relationale DB als docker-compose-Service. **Vorschlag: MariaDB 11** (Blueprint-Default).
  Begründung: Alt-System nutzte SQL Server; Blueprint-Default ist MariaDB 11. PostgreSQL 16 wäre die
  Alternative „wenn Spec es verlangt" — Spec verlangt keine bestimmte DB. → offene Entscheidung.
- [ ] spring-data-jpa — JPA-Persistenz für das Beleg-Domänenmodell
- [ ] db-migrations — versionierte Schema-Migrationen (Flyway)
- [ ] mailpit — lokaler SMTP-Test-Server für die Prüfer-Benachrichtigungen
- [ ] file-storage — Ablage/Verarbeitung der PDF/PNG-Belegdateien
- [ ] pdf-to-image — PDF→PNG-Konvertierung für die Belegvorschau (Alt-System: PdfConverter)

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
- MariaDB 11 (Vorschlag) als docker-compose-Service; PostgreSQL 16 als Alternative.
- Mailpit latest als docker-compose-Service.
- Claude-Plugin-Marktplätze: `anthropics/skills`, `trailofbits/skills`.

## Git-Remote

<wird nach Review erfragt (Schritt 7)>
