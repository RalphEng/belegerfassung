# SPEC — Belegerfassung (Neuimplementierung)

## Ziel

Neuentwicklung des Barbuda-**Beleg-Management-Systems** ("Belegerfassung") als eigenständige
Anwendung mit modernem Stack.
Die fachlichen Anforderungen stammen aus dem bestehenden .NET-/AngularJS-System (Barbuda) und sind
vollständig in den beigelegten Analyse-Dokumenten beschrieben.
Die Software wird **neu** umgesetzt — keine Migration, keine Code-Übernahme.

## Technologie-Vorgabe (vom Auftraggeber)

- **Backend:** Java / Spring (Spring Boot, Maven)
- **Frontend:** React
- **Persistenz:** relationale Datenbank

Der ursprüngliche Stack (.NET Framework 4.8, ASP.NET MVC, AngularJS 1.4, NHibernate, Spring.NET,
SQL Server) dient ausschließlich als **fachliche Referenz**, nicht als technische Vorlage.

## Fachlicher Umfang (Kurzfassung)

Erfassung, Verwaltung, Prüfung und Freigabe von Eingangsrechnungen (Belegen):

- PDF-Belegerfassung mit Vorschau und visueller Positions-Markierung (Y-Koordinaten)
- Zuordnung von Positionen zu Projektvorgängen, Kostenträgern, Kostenstellen, Buchungskonten und Prüfern
- Mehrstufiger Prüf-/Freigabe-Workflow (Vier-Augen-Prinzip)
- CSV-Export für ERP-Integration (ursprünglich Sage)
- Stornobuchungen mit Beleg-Verkettung (Predecessor)
- Duplikatserkennung
- E-Mail-Benachrichtigungen an Prüfer

Details, Domänenmodell, Workflows und Geschäftsregeln: siehe Referenz-Dokumente.

## Referenz-Dokumente

Die vollständigen Anforderungen liegen unter [`docs/`](docs/):

- [`docs/BELEG_ANALYSIS.md`](docs/BELEG_ANALYSIS.md) — Architektur- und Feature-Dokumentation des Beleg-Management-Systems.
- [`docs/BARBUDA_CORE_DOMAIN.md`](docs/BARBUDA_CORE_DOMAIN.md) — vollständiges Domänenmodell (Entitäten, Interfaces, Beziehungen).

## Abgrenzung / Offene Punkte

- Das Flowers-Subsystem (externe API-Integration) ist im Altsystem parallel und entkoppelt — ob
  es in der Neuimplementierung Teil des ersten Umfangs ist, ist offen.
- ERP-Zielsystem für den Export (Sage vs. generisch) ist zu klären.
- Konkrete Datenbank-Wahl und Authentifizierung/Autorisierung sind im Setup zu entscheiden.
