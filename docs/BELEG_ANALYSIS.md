# BELEG_ANALYSIS.md

**Barbuda Beleg-Management-System - Architektur- und Feature-Dokumentation**

Version: 1.0
Erstellt: 2025-12-02
Technologie-Stack: .NET Framework 4.8, ASP.NET MVC, AngularJS 1.4, NHibernate, Spring.NET

---

## Inhaltsverzeichnis

1. [Überblick](#1-überblick)
2. [Architektur (Backend)](#2-architektur-backend)
3. [API-Layer](#3-api-layer)
4. [Frontend (AngularJS)](#4-frontend-angularjs)
5. [Workflows und Geschäftsprozesse](#5-workflows-und-geschäftsprozesse)
6. [Technologie-Stack und Konfiguration](#6-technologie-stack-und-konfiguration)
7. [Testing](#7-testing)
8. [Best Practices und Patterns](#8-best-practices-und-patterns)
9. [Anhang](#9-anhang)

---

## 1. Überblick

### 1.1 Einführung

Das **Beleg-Management-System** (auch "Belegerfassung" oder "Invoice Acquisition") ist ein zentrales Modul der Barbuda-Anwendung zur Erfassung, Verwaltung, Prüfung und Freigabe von Eingangsrechnungen (Belegen).
Es ermöglicht die digitale Verarbeitung von PDF-Rechnungen mit visueller Position-Markierung, Zuordnung zu Projektvorgängen und Kostenträgern sowie einen mehrstufigen Freigabe-Workflow.

### 1.2 Hauptfunktionen

**Kernfunktionalitäten:**

1. **PDF-Belegerfassung:** Upload und Konvertierung von PDF-Rechnungen zu PNG-Vorschaubildern
2. **Visuelle Position-Markierung:** Markierung von Rechnungspositionen direkt auf dem PDF-Vorschaubild
3. **Zuordnungslogik:** Zuordnung von Positionen zu:
   - Projektvorgängen (IProjectTask)
   - Kostenträgern (CostUnit)
   - Kostenstellen (CostCenter)
   - Buchungskonten (Debit/Credit Accounts)
   - Prüfern (Verifier Resources)
4. **Prüf-Workflow:** Mehrstufiger Freigabeprozess mit Prüfer-Zuordnung
5. **Export-Funktionalität:** CSV-Export für Sage ERP-Integration
6. **Stornobuchungen:** Erstellung von Stornorechnungen mit Negativbuchungen
7. **Duplikatserkennung:** Automatische Erkennung bereits erfasster Rechnungen
8. **E-Mail-Benachrichtigungen:** Automatische Benachrichtigung von Prüfern (CronJob)

### 1.2.1 Systemkontext und angrenzende Systeme

Die Belegverwaltung interagiert mit folgenden Akteuren und externen Systemen:

**Akteure:**

- **Belegerfasser**: Mitarbeiter, die Belege (Eingangsrechnungen) im System erfassen und Positionen zuordnen
- **Belegprüfer**: Mitarbeiter (typischerweise Projektleiter), die ihnen zugewiesene Belegpositionen freigeben
- **Administrator**: Benutzer mit erweiterten Rechten zur Bearbeitung bereits abgeschlossener Belege

**Angrenzende Systeme:**

- **Sage ERP**: Liefert Stammdaten (Kreditoren, Konten, Steuercodes) und empfängt exportierte Belege als CSV
- **Flowers**: Externes Rechnungserfassungssystem, das Belege per API an Barbuda liefert
- **Dateisystem**: PDF-Dateien werden im konfigurierten Verzeichnis (`invoiceDirectory`, `inboxDirectory`) abgelegt und verarbeitet

Die beiden Teilsysteme (Legacy und Flowers) sind technisch voneinander getrennt.
Sie verwenden unterschiedliche Domain-Modelle und Services.
Eine Konvertierung oder ein Mapping zwischen den Systemen findet nicht statt.

```mermaid
graph TB
    subgraph Akteure
        BE[Belegerfasser]
        BP[Belegprüfer]
    end

    subgraph "Barbuda Belegverwaltung"
        subgraph "Legacy-System"
            BV1[BillingApiController V1]
            BS[BillingService]
            INV[Invoice / InvoicePosition]
        end
        subgraph "Flowers-System"
            FIC[FlowersInvoiceApiController V3]
            FIS[FlowersInvoiceService]
            FI[FlowersInvoice / FlowersInvoiceItem]
        end
    end


    SAGE[(Sage ERP)]
    FL[Flowers API]
    FS[(Dateisystem<br/>PDF-Verzeichnisse)]


    BE --> BV1
    BP --> BV1
    FL --> FIC

    BV1 --> BS
    BS --> INV
    BS --> FS
    BS -->|CSV-Export| SAGE
    SAGE -->|Stammdaten| BS

    FIC --> FIS
    FIS --> FI
```

**Dateisystem-Operationen der Services:**

**Prozessstart im Legacy-System:**

Der Prozess wird **vom Nutzer über die GUI initiiert**, nicht automatisch durch das System:

1. **Nutzer öffnet Erfassen-Ansicht** - Frontend ruft `GET /GetUnprocessed` auf
2. **System scannt InboxDirectory** - `BillingService.GetUnprocessedInvoices()` listet alle PDFs im Inbox-Verzeichnis (es wird nur genau dieses eine Verzeichniss, ohne Unterverzeichnisse, gescannt)
3. **Nutzer wählt PDF aus** - Erfassungs-Modal öffnet sich mit PDF-Vorschau
4. **Nutzer füllt Daten aus** - Kreditor, Rechnungsnummer, Datum, Betrag, Positionen
5. **Nutzer speichert** - `POST /invoices` erstellt Invoice-Record und verschiebt PDF in das Archiv-Verzeichnis

Es gibt **keinen automatischen Scan-Mechanismus** (kein CronJob, kein FileSystemWatcher).
Das Verzeichnis wird ausschließlich on-demand gescannt, wenn ein Nutzer die GUI aufruft.

Alle Dateioperationen verwenden `ImpersonationService` für Zugriff auf Netzwerk-Shares mit Service-Account-Rechten.

```
inboxDirectory/                    invoiceDirectory/
├── Rechnung_12345.pdf    →       ├── 2025/
├── Rechnung_12345.png    →       │   ├── 01/
└── ...                           │   │   ├── Rechnung_12345.pdf
                                  │   │   └── Rechnung_12345.png
                                  │   ├── 02/
                                  │   └── ...
                                  └── 2024/
                                      └── ...
```

**Ablauf der Verschiebung** (Quelle: `BillingService.MoveToInvoiceDirectory()`):

1. **Zielverzeichnis ermitteln:** `invoiceDirectory/{Jahr}/{Monat}/` basierend auf dem Rechnungsdatum (`Invoice.InvoiceDate`)
2. **Verzeichnis erstellen:** Falls das Monats-Verzeichnis nicht existiert, wird es angelegt
3. **Namenskonflikt-Behandlung:** Falls eine Datei mit gleichem Namen bereits existiert, wird ein zufälliger Suffix an den Dateinamen angehängt
4. **Dateien verschieben:** Sowohl PDF als auch PNG werden verschoben (per `File.Move`)
5. **Pfad speichern:** Der neue Pfad des PNG wird in `Invoice.ImagePath` gespeichert

- Die Original-Dateien im `inboxDirectory` werden **verschoben**
- Der in der Datenbank gespeicherte `ImagePath` zeigt auf das **PNG** im Archiv-Verzeichnis
- Das zugehörige **PDF** liegt im selben Verzeichnis mit identischem Basisnamen (nur andere Extension)
- Bei Stornierungen oder Soft-Deletes bleiben die Dateien im Archiv erhalten


### 1.3 Business Value

- **Digitalisierung:** Papierloses Rechnungsmanagement
- **Transparenz:** Nachvollziehbarkeit aller Belege und Zuordnungen
- **Kontrolle:** Mehrstufiger Freigabeprozess mit Vier-Augen-Prinzip
- **Integration:** Nahtlose Integration mit Sage ERP, Projektverwaltung und Controlling
- **Compliance:** Revisionssichere Archivierung mit Dokumenten-Verlinkung in Sage
- **Effizienz:** Automatisierung von Routineaufgaben und E-Mail-Benachrichtigungen

### 1.4 Zwei parallele Systeme

Das Beleg-Management besteht aus **zwei parallelen Systemen**, die unterschiedliche Erfassungsmethoden abbilden:

#### 1.4.1 Legacy-System (Invoice-based)

**Hauptkomponenten:**
- `Invoice` - Hauptbeleg
- `InvoicePosition` - Rechnungsposition mit Buchungskonten
- `InvoiceSubposition` - Unterposition mit Projektzuordnung

**Charakteristika:**
- PDF-basierte manuelle Erfassung
- Visuelle Markierung auf PNG-Vorschau
- Y-Koordinaten-basierte Positionsmarkierung (YStart, YEnd)
- Vollständige Kontrolle über alle Felder
- Prüfer-Workflow mit Freigabestatus (IsVerified)
- Export als CSV für Sage-Import
- Referenznummern-Vergabe (z.B. "2025-01 00042")

**Workflow:**
```
PDF-Upload → PNG-Konvertierung → Erfassung → Positionsmarkierung →
Zuordnung → Prüferfreigabe → Export → Abschluss
```

#### 1.4.2 Flowers-System (externe API-Integration)

**Hauptkomponenten:**
Die folgenden Klassen sind vollwertige Domain-Objekte, die von `DomainEntityWithId` erben und über NHibernate in eigenen Datenbanktabellen persistiert werden (Quelle: `FlowersInvoice.cs` Zeile 10, `FlowersInvoiceItem.cs` Zeile 11):

- `FlowersInvoice` - Beleg aus externer Flowers-API (Tabelle: `tblFlowersInvoice`)
- `FlowersInvoiceItem` - Belegposition aus Flowers (Tabelle: `tblFlowersInvoiceItem`)

**Kein Mapping zu Legacy-Objekten:**
Die Flowers-Objekte werden **parallel** zu den Legacy-Objekten (`Invoice`, `InvoicePosition`) genutzt und **nicht** auf diese gemappt.
Der `FlowersInvoiceService` (Quelle: `FlowersInvoiceService.cs`) arbeitet ausschließlich mit `FlowersInvoice` und `FlowersInvoiceItem` über eigene DAOs (`FlowersInvoiceDao`, `FlowersInvoiceItemDao`).
Es gibt keine Code-Stellen, die eine Konvertierung zwischen den beiden Modellen vornehmen

**Charakteristika:**
- Integration mit externer Rechnungserfassungs-API "Flowers"
- Automatisierter Import von vorerfassten Daten
- Vereinfachtes Datenmodell (weniger Felder)
- Link zum externen System (Link-Property)
- Separate API-Endpunkte (FlowersInvoiceApiController)
- Abrechnungsperioden (BillingPeriod)


### 1.5 Systemkontext

Der Systemkontext zeigt, wie die Belegverwaltung in die Gesamtarchitektur eingebettet ist.
Das Legacy-System und das Flowers-System sind zwei unabhängige Erfassungswege für Belege, die parallel existieren.

**Datenfluss SageInvoiceExportConnector:**
Der `SageInvoiceExportConnector` transportiert Daten **von Barbuda nach Sage** (Quelle: `SageInvoiceExportConnector.cs`, Methode `Export()` Zeile 82-86).
Er schreibt Projektrechnungs-Daten in Sage-Buchungsserver-Tabellen (`SanBsDocument`, `SanBsDocumentPosition`, `SanBsMessage`).

**Zugriffsmethode auf Sage:**
Der Zugriff auf Sage erfolgt über **direkten Datenbankzugriff** auf die Sage-Datenbank.
Die DAOs (`SanBsDocumentDao`, `SanBsMessageDao`) verwenden NHibernate mit einer separaten `sageSessionFactory`, die auf die Sage-Datenbank zeigt.
Zusätzlich exportiert der `BillingService` Belege als **CSV-Dateien**, die manuell in Sage importiert werden.

```mermaid
graph TB

    BE["👤 Belegerfasser"]
    BP["👤 Belegprüfer"]

    subgraph "Barbuda Belegverwaltung"

        subgraph "Frontend"
            ANG["🌐 AngularJS Frontend<br/>billing.template.html"]
        end

        subgraph "Legacy-System APIs"
            BV1["BillingApiController V1<br/>Barbuda.Web"]
            BV3["BillingApiController V3<br/>Barbuda.WebApi"]
        end

        subgraph "Flowers-System API"
            FIC["FlowersInvoiceApiController V3<br/>Barbuda.WebApi"]
        end

        subgraph "Service Layer"
            BS["⚙️ BillingService<br/>Legacy-Belege"]
            FIS["⚙️ FlowersInvoiceService<br/>Flowers-Belege"]
        end

        subgraph "Data Access"
            ID["📦 InvoiceDao"]
            FID["📦 FlowersInvoiceDao"]
        end

        DB[("🗄️ SQL Server<br/>barbudaSessionFactory")]

        subgraph "Hintergrundprozesse"
            CJ["⏰ BillingEmailNotificationJob"]
        end

        CSV["⚙️ CSV-Export<br/>für Sage-Import"]

    end

    subgraph "Sage ERP System"
        SAGE["💼 Sage Anwendung"]
        SAGEDB[("🗄️ Sage DB<br/>sageSessionFactory")]
        SAGE-->|Datenbankzugriff| SAGEDB
    end

    CSVDATEI["📁 CSV-Dateien für Sage-Import"]

    FS["📁 Dateisystem<br/>PDF/PNG"]
    SMTP["📧 SMTP Server"]
    FL["🌍 Flowers API<br/>extern"]

    BE -->|Browser| ANG
    BP -->|Browser| ANG
    ANG --> BV1
    ANG --> BV3
    FL -->|REST| FIC

    BV1 --> BS
    BV3 --> BS
    FIC --> FIS

    BS --> ID
    BS --> FS
    BS --> CSV
    FIS --> FID

    ID --> DB
    FID --> DB

    CJ --> BS
    CJ --> SMTP

    CSV --> |erstellen | CSVDATEI
    CSVDATEI -.->|👤 manueller Import| SAGE
    BS -->|Stammdaten lesen| SAGEDB
```

**Komponentenbeschreibungen:**

| Komponente | Beschreibung |
|------------|--------------|
| **BillingApiController** | REST-API für Legacy-Belegerfassung, CRUD-Operationen, Export |
| **FlowersInvoiceApiController** | REST-API für Flowers-Belege, empfängt Daten von externer Flowers-API |
| **BillingService** | Zentrale Geschäftslogik für Legacy-Belege, PDF-Verarbeitung, CSV-Export |
| **FlowersInvoiceService** | Geschäftslogik für Flowers-Belege, keine PDF-Verarbeitung |
| **InvoiceDao / FlowersInvoiceDao** | NHibernate-basierte Datenzugriffsschicht |
| **BillingEmailNotificationJob** | Cron-Job für E-Mail-Benachrichtigungen an Prüfer |
| **CSV-Export** | Generiert Sage-kompatible CSV-Dateien für manuellen Import |


### 1.6 Benutzerrollen und Berechtigungen

**Hauptrollen:**

1. **Belegerfasser (Invoice Acquirer):**
   - Darf Belege erfassen, bearbeiten und löschen
   - Vollzugriff auf alle Belege
   - Kann Positionen anlegen und allen Prüfern zuordnen
   - Kann Belege exportieren
   - Permission: `canUserAcquireInvoices`

2. **Belegprüfer (Invoice Verifier):**
   - Kann nur eigene Positionen freigeben
   - Sieht nur Belege mit eigenen Positionen
   - Kann Positionen auf "geprüft" setzen
   - Erhält E-Mail-Benachrichtigungen für offene Positionen
   - Permission: `canUserVerifyInvoices`

3. **Kombinierte Rolle:**
   - Benutzer können beide Rollen haben
   - Unterschiedliche UI-Modi je nach Rolle

**Berechtigungsprüfung:**
- Frontend: [securityService.js](Barbuda.Web/Scripts/app/services/security.service.js)
- Backend: Spring.NET Security-Integration

---

## 2. Architektur (Backend)

### 2.1 Layered Architecture

Das Beleg-Management folgt einer klassischen **Layered Architecture** mit klarer Trennung der Verantwortlichkeiten:

**Analyse des inneren Aufbaus:**

Der Presentation Layer besteht aus zwei getrennten Controller-Gruppen:

1. **Legacy-System Controller** (`BillingApiController` in V1 und V3) rufen den `BillingService` auf
2. **Flowers-System Controller** (`FlowersInvoiceApiController` in V3) rufen den `FlowersInvoiceService` auf

Der `FlowersInvoiceService` nutzt **nicht** den `BillingService` (Quelle: `FlowersInvoiceService.cs` - keine Dependency auf `IBillingService`).
Die beiden Systeme sind vollständig entkoppelt und teilen nur den `IProjectService` für die Validierung von Projektvorgängen.

```mermaid
graph TB
    subgraph "Presentation Layer"
        subgraph "Legacy Controllers"
            BC1[BillingApiController V1<br/>Barbuda.Web]
            BC3[BillingApiController V3<br/>Barbuda.WebApi]
        end
        subgraph "Flowers Controllers"
            FC[FlowersInvoiceApiController V3<br/>Barbuda.WebApi]
        end
    end

    subgraph "Service Layer"
        BS[BillingService]
        FIS[FlowersInvoiceService]
        PS[ProjectService]
    end

    subgraph "Data Access Layer"
        ID[InvoiceDao]
        FID[FlowersInvoiceDao]
        FIID[FlowersInvoiceItemDao]
    end

    subgraph "Domain Layer"
        INV[Invoice]
        IP[InvoicePosition]
        ISP[InvoiceSubposition]
        FI[FlowersInvoice]
        FII[FlowersInvoiceItem]
    end

    BC1 --> BS
    BC3 --> BS
    FC --> FIS

    BS --> ID
    BS --> PS
    FIS --> FID
    FIS --> FIID
    FIS --> PS

    ID --> INV
    ID --> IP
    ID --> ISP
    FID --> FI
    FIID --> FII
```


### 2.2 Domain-Modelle (Legacy-System)

Das Domain-Modell des Legacy-Systems bildet eine hierarchische Struktur von Belegen ab:

Ein **Invoice** (Beleg) ist das Wurzelelement und repräsentiert eine Eingangsrechnung mit Kopfdaten wie Rechnungsnummer, Kreditor und Gesamtbetrag.
Jeder Beleg enthält eine oder mehrere **InvoicePositions** (Rechnungspositionen), die einzelne Buchungszeilen mit Soll-/Habenkonto und einem zugewiesenen Prüfer darstellen.
Die Positionen können optional in **InvoiceSubpositions** (Unterpositionen) aufgeteilt werden, um Beträge auf verschiedene Projektvorgänge oder Kostenträger zu verteilen.

Die Beziehung **Predecessor** ermöglicht die Verkettung von Belegen bei Stornierungen: Ein Storno-Beleg verweist auf den Original-Beleg als Vorgänger

**Projekt-Zuordnung:** Die Zuordnung zu Projekten erfolgt **nicht** auf der InvoicePosition-Ebene, sondern auf der **InvoiceSubposition-Ebene**.
Jede Unterposition kann einen Projektvorgang (`ProjectTaskId` → `IProjectTask`), einen Kostenträger (`CostUnitId`) und eine Kostenstelle (`CostCenterId`) referenzieren.
Diese Struktur ermöglicht die Aufteilung einer Rechnungsposition auf mehrere Projektvorgänge.
Die Analyse von Backend und Frontend zeigt ein **implizites Design-Muster**: Jede `InvoicePosition` sollte mindestens eine `InvoiceSubposition` besitzen, allerdings wird dies nicht durch explizite Constraints erzwungen, sondern durch das Frontend-Verhalten und die Geschäftslogik sichergestellt.
_(Dies wird jedoch **nicht** durch Constraints erzwungen -> Es sind inkonsistente Zustände möglich!)_
(Export-Logik: Die CSV-Export-Logik in `BillingService.CreateCsvExportForSingleInvoice()` (Zeile 653-713) iteriert über `InvoiceSubpositions` - eine Position ohne Subpositionen würde keine Export-Zeile erzeugen)


```mermaid
classDiagram
    class Invoice {
        +string InvoiceNumber
        +string ReferenceNumber
        +DateTime InvoiceDate
        +decimal InvoiceTotal
        +IList~InvoicePosition~ InvoicePositions
        +bool IsClosed
        +Invoice CreateCancellation()
        +Invoice Copy()
    }

    class InvoicePosition {
        +string PositionNumber
        +decimal Total
        +decimal Tax
        +int YStart
        +int YEnd
        +bool IsVerified
        +IList~InvoiceSubposition~ InvoiceSubpositions
        +void SetVerified()
    }

    class InvoiceSubposition {
        +int SubPositionNumber
        +decimal SubTotal
        +TypedObjectId~IProjectTask~ ProjectTaskId
        +ObjectId CostUnitId
        +ObjectId CostCenterId
    }

    class FlowersInvoice {
        +string Number
        +float Amount
        +string Link
        +string BillingPeriod
    }

    class FlowersInvoiceItem {
        +int Number
        +float Amount
        +int Tax
        +TypedObjectId~IProjectTask~ ProjectTaskId
        +ThirdPartyCostItem ThirdPartyCostItem
    }

    class ThirdPartyCostItem {
        +float Amount
        +string Name
        +TypedObjectId~IProjectTask~ ProjectTaskId
    }

    Invoice "1" --> "*" InvoicePosition : positions
    InvoicePosition "1" --> "*" InvoiceSubposition : subpositions
    Invoice "0..1" --> "0..1" Invoice : predecessor
    FlowersInvoice "1" --> "*" FlowersInvoiceItem : items
    InvoiceSubposition ..> IProjectTask : ProjectTaskId
    FlowersInvoiceItem ..> IProjectTask : ProjectTaskId
    FlowersInvoiceItem "1" --> "0..1" ThirdPartyCostItem : thirdPartyCostItem
    ThirdPartyCostItem ..> IProjectTask : ProjectTaskId
```

#### 2.2.1 Invoice (Hauptbeleg)

**Datei:** [Barbuda.Core/src/Domain/Billing/Invoice.cs](Barbuda.Core/src/Domain/Billing/Invoice.cs)

**Hauptentität** für Eingangsrechnungen mit vollständiger Beleg-Information.

**Wichtige Properties:**

| Property | Typ | Beschreibung |
|----------|-----|--------------|
| `InvoiceNumber` | `string` | Rechnungsnummer des Lieferanten |
| `ReferenceNumber` | `string` | Interne Belegnummer (z.B. "2025-01 00042") |
| `ImagePath` | `string` | Pfad zum PNG-Vorschaubild |
| `InvoiceDate` | `DateTime` | Rechnungsdatum |
| `AcquisitionDate` | `DateTime` | Erfassungsdatum |
| `CreateDate` | `DateTime` | Erstellungsdatum (readonly) |
| `InvoiceTotal` | `decimal` | Bruttobetrag |
| `InvoiceNet` | `decimal` | Nettobetrag |
| `CurrencyCode` | `string` | Währungscode (ISO 3-stellig) |
| `ExchangeRate` | `decimal` | Wechselkurs |
| `InvoiceType` | `InvoiceType` | Enum: Debit (Rechnung) / Credit (Gutschrift) |
| `CreatorId` | `TypedObjectId<IResource>` | Erfasser |
| `CreditorId` | `ObjectId` | Kreditor (Lieferant) |
| `InvoicePositions` | `IList<InvoicePosition>` | Rechnungspositionen |
| `IsClosed` | `bool` | Beleg abgeschlossen (exportiert) |
| `IsDeleted` | `bool` | Beleg gelöscht |
| `IsCancellation` | `bool` | Ist Stornobuchung |
| `IsScan` | `bool` | Ist gescanntes Dokument |
| `Predecessor` | `Invoice` | Vorgänger-Beleg (bei Storno) |
| `InvoiceText` | `string` | Anmerkung zum Beleg |


**Das IsDeleted-Flag:**

Das `IsDeleted`-Flag markiert einen Beleg als logisch gelöscht, ohne ihn physisch aus der Datenbank zu entfernen (Soft Delete).

**Wichtige Unterscheidung: Erfolgreiche Verarbeitung vs. Löschung**

Die **normale erfolgreiche Verarbeitung** (CSV-Export über `/GetInvoiceCsv`) setzt **nicht** `IsDeleted`, sondern nur `IsClosed = true` (Quelle: `BillingService.cs`, Methode `CreateCsvExportMemoryStream()`, Zeile 145).
Der Beleg bleibt vollständig im System sichtbar und kann später wieder gefunden werden.

Das `IsDeleted`-Flag wird nur in folgenden Sonderfällen gesetzt:

1. **Stornieren und löschen:**
   Ist eine von zwei Stornierungoptionen, siehe Kapitel [5.5 Storno-Workflow](#55-storno-workflow)

2. **Manuelle Löschung durch Benutzer:**
   Erfasser können einen nicht exportierten Beleg manuell über die GUI löschen (API-Endpunkt `DELETE /invoices/{invoiceId}`).

**Auswirkungen des Flags:**

- Gelöschte Belege werden in allen DAO-Abfragen ausgefiltert (z.B. `InvoiceDao.GetAllInvoicesInVerification()` prüft `IsDeleted = false`)
- In der Listenansicht erhalten gelöschte Belege den Status "deleted"
- Die `Copy()`-Methode wirft eine Exception, wenn versucht wird, einen gelöschten Beleg zu kopieren (Quelle: `Invoice.cs`, Zeile 276-278)
- PDF- und PNG-Dateien werden **nicht** gelöscht, nur die Datenbank-Markierung erfolgt

**Lifecycle-States:**

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Erfasst: CreateInvoice()
    Erfasst --> InPrüfung: Position hinzugefügt
    InPrüfung --> Geprüft: Alle Positionen geprüft
    Geprüft --> Exportiert: CSV-Export
    Exportiert --> Abgeschlossen: IsClosed = true
    Erfasst --> Gelöscht: IsDeleted = true
    Abgeschlossen --> Storniert: CreateCancellation()
    Storniert --> NeuErfasst: CreateNewFromCancellation()
```

**Technische Abbildung der Zustände:**

Der Beleg-Lifecycle ist **nicht** durch ein einzelnes Status-Enum abgebildet, sondern durch eine **Kombination mehrerer Boolean-Flags und abgeleiteter Zustände** (Quelle: `Invoice.cs` und `InvoicePosition.cs`):

| Zustand | Abbildung im Code | Beschreibung |
|---------|-------------------|--------------|
| Erfasst | `IsClosed = false`, `IsDeleted = false`, keine Positionen oder ungeprüft | Beleg angelegt, noch nicht in Prüfung |
| InPrüfung | `IsClosed = false`, mindestens eine Position mit `IsVerified = false` | Positionen vorhanden, aber nicht alle geprüft |
| Geprüft | `IsClosed = false`, alle Positionen mit `IsVerified = true` | Alle Positionen freigegeben, Export möglich |
| Abgeschlossen | `IsClosed = true` | CSV-Export erfolgt |
| Gelöscht | `IsDeleted = true` | Soft Delete, Beleg ausgeblendet |
| Storniert | Neuer Beleg mit `IsCancellation = true`, `Predecessor` zeigt auf Original | Storno-Beleg erstellt |
| NeuErfasst | Neuer Beleg mit `Predecessor` zeigt auf Storno-Beleg | Korrektur-Beleg erstellt |

**Verwendete Flags:**

- **`IsClosed`** (Invoice): Beleg wurde exportiert und abgeschlossen
- **`IsDeleted`** (Invoice): Beleg wurde logisch gelöscht (Soft Delete)
- **`IsCancellation`** (Invoice): Beleg ist eine Stornobuchung
- **`IsScan`** (Invoice): Beleg wurde gescannt (nicht manuell erfasst)
- **`IsVerified`** (InvoicePosition): Position wurde vom Prüfer freigegeben
- **`InvoiceType`** (Enum): Rechnung (`Debit = 1`) oder Gutschrift (`Credit = 2`)

**Erklärung der Zustände Storniert und NeuErfasst:**

Die Zustände "Storniert" und "NeuErfasst" im Diagramm repräsentieren keine expliziten Status-Felder, sondern beschreiben Beziehungszustände zwischen Belegen:

**Storniert (CreateCancellation):**
Wenn ein abgeschlossener Beleg storniert wird (Quelle: `Invoice.cs`, Methode `CreateCancellation()`, Zeile 312-327):

1. Der Original-Beleg bleibt **unverändert** in der Datenbank (IsClosed = true)
2. Ein **neuer Storno-Beleg** wird erstellt mit:
   - `IsCancellation = true`
   - `Predecessor` verweist auf den Original-Beleg
   - Referenznummer mit Suffix "S" (z.B. "2025-01 00042S")
   - Getauschte Soll-/Haben-Konten (`ToggleAccounts()`)
   - Invertierter InvoiceType (Debit zu Credit oder umgekehrt)

**NeuErfasst (CreateNewFromCancellation):**
Wenn aus einer Stornierung ein neuer Beleg erstellt wird (Quelle: `Invoice.cs`, Methode `CreateNewFromCancellation()`, Zeile 251-269):

1. Der Storno-Beleg bleibt **unverändert**
2. Ein **neuer korrigierter Beleg** wird erstellt aus dem **ursprünglichen Original-Beleg** (Predecessor des Storno-Belegs)
3. Der neue Beleg hat:
   - `Predecessor` verweist auf den Storno-Beleg
   - Leere Referenznummer (wird bei Export neu vergeben)
   - Alle Positionen auf ungeprüft gesetzt (`RevokeVerification()`)

**Beispiel mit Datensätzen:**

| Schritt | Beleg-ID | ReferenceNumber | IsCancellation | IsClosed | Predecessor |
|---------|----------|-----------------|----------------|----------|-------------|
| 1. Original erfasst und exportiert | 1 | 2025-01 00042 | false | true | null |
| 2. Stornierung erstellt | 2 | 2025-01 00042S | **true** | false | Beleg 1 |
| 3. Storno exportiert | 2 | 2025-01 00042S | true | **true** | Beleg 1 |
| 4. Neu erfasst aus Storno | 3 | (leer) | false | false | Beleg 2 |
| 5. Korrektur exportiert | 3 | 2025-01 00050 | false | true | Beleg 2 |

Nach vollständiger Korrektur existieren 3 Datensätze in der Datenbank, die über Predecessor miteinander verkettet sind

#### 2.2.2 InvoicePosition (Rechnungsposition)

**Datei:** [Barbuda.Core/src/Domain/Billing/InvoicePosition.cs](Barbuda.Core/src/Domain/Billing/InvoicePosition.cs)

**Rechnungsposition** mit Buchungskonten, Steuersatz und visueller Markierung auf dem PDF.

**Wichtige Properties:**

| Property | Typ | Pflicht | Beschreibung |
|----------|-----|---------|--------------|
| `PositionNumber` | `string` | Ja | Positionsnummer (z.B. "1", "1a", "1b") |
| `Invoice` | `Invoice` | Ja | Parent-Beleg (readonly) |
| `Total` | `decimal` | Ja | Betrag der Position (netto) |
| `Tax` | `decimal` | Nein | Steuersatz (%) |
| `TaxCode` | `int` | Nein | Steuercode (z.B. 101) |
| `AccountDebitId` | `ObjectId` | Ja | Sollkonto |
| `AccountCreditId` | `ObjectId` | Ja | Habenkonto |
| `VerifierResourceId` | `TypedObjectId<IResource>` | Ja | Zuständiger Prüfer |
| `IsVerified` | `bool` | - | Position freigegeben (Default: false) |
| `YStart` | `int` | Nein | Y-Koordinate Start (Pixel) |
| `YEnd` | `int` | Nein | Y-Koordinate Ende (Pixel) |
| `BookingText` | `string` | Nein | Buchungstext |
| `AnnotationText` | `string` | Nein | Anmerkungstext |
| `InvoiceSubpositions` | `IList<InvoiceSubposition>` | - | Unterpositionen

**Y-Koordinaten für visuelle Markierung:**
- `YStart` und `YEnd` definieren einen horizontalen Streifen auf dem PNG-Vorschaubild
- Ermöglicht visuelle Hervorhebung der Position auf dem Beleg
- Pixel-basiert, relativ zur PNG-Höhe



#### 2.2.3 InvoiceSubposition (Unterposition)

**Datei:** [Barbuda.Core/src/Domain/Billing/InvoiceSubposition.cs](Barbuda.Core/src/Domain/Billing/InvoiceSubposition.cs)

**Unterposition** für die Zuordnung zu Projektvorgängen und Kostenträgern. Eine Position kann in mehrere Unterpositionen aufgeteilt werden.

**Wichtige Properties:**

| Property | Typ | Beschreibung |
|----------|-----|--------------|
| `SubPositionNumber` | `int` | Fortlaufende Nummer |
| `InvoicePosition` | `InvoicePosition` | Parent-Position (readonly) |
| `SubTotal` | `decimal` | Teilbetrag |
| `ProjectTaskId` | `TypedObjectId<IProjectTask>` | Projektvorgang |
| `CostUnitId` | `ObjectId` | Kostenträger (optional) |
| `CostCenterId` | `ObjectId` | Kostenstelle (optional) |

**Verwendung:**
- Ermöglicht Aufteilung einer Position auf mehrere Projektvorgänge
- Beispiel: Position "1" mit 1000 EUR wird aufgeteilt in:
  - Subposition 1: 600 EUR → Projekt A, Task "Entwicklung"
  - Subposition 2: 400 EUR → Projekt B, Task "Konzeption"

#### 2.2.4 InvoiceType (Enum)

**Datei:** [Barbuda.Core/src/Domain/Billing/InvoiceType.cs](Barbuda.Core/src/Domain/Billing/InvoiceType.cs)

```csharp
public enum InvoiceType {
    Debit = 1,   // Rechnung (Sollbuchung)
    Credit = 2   // Gutschrift (Habenbuchung)
}
```

**Verwendung:**
- Bestimmt Buchungsrichtung (Soll/Haben)
- Wird bei Stornobuchungen automatisch getauscht
- Beeinflusst CSV-Export-Format

### 2.3 Domain-Modelle (Flowers-System)

#### 2.3.1 FlowersInvoice

**Datei:** [Barbuda.Core/src/Domain/Billing/Flowers/FlowersInvoice.cs](Barbuda.Core/src/Domain/Billing/Flowers/FlowersInvoice.cs)

**Vereinfachtes Beleg-Modell** für Rechnungen aus der externen Flowers-API.

`FlowersInvoice` ist ein **Domain-Modell, das in der Datenbank persistiert wird** (Tabelle: `tblFlowersInvoice`).
Die Klasse erbt von `DomainEntityWithId` und hat ein NHibernate-Mapping.
Sie wird sowohl für die Persistierung als auch für die API-Kommunikation verwendet.
Für die API-Übergabe existiert zusätzlich ein DTO (`FlowersInvoiceDto`), aus dem das Domain-Objekt erstellt werden kann (siehe Konstruktor in `FlowersInvoice.cs`, Zeile 58-78)

**Properties:**

| Property | Typ | Beschreibung |
|----------|-----|--------------|
| `Number` | `string` | Belegnummer |
| `Amount` | `float` | Gesamtbetrag |
| `Date` | `DateTime` | Belegdatum |
| `CreditorName` | `string` | Lieferantenname |
| `CreditorNumber` | `string` | Lieferantennummer |
| `CurrencyCode` | `string` | Währung |
| `CostUnit` | `string` | Kostenträger |
| `BillingPeriod` | `string` | Abrechnungsperiode |
| `Link` | `string` | Link zum Beleg in Flowers |

**Unterschiede zu Invoice:**
- Keine visuelle Positionsmarkierung
- Keine Y-Koordinaten
- Keine Prüfer-Workflow
- Vereinfachtes Datenmodell
- Externe Referenz (Link)

#### 2.3.2 FlowersInvoiceItem

**Datei:** [Barbuda.Core/src/Domain/Billing/Flowers/FlowersInvoiceItem.cs](Barbuda.Core/src/Domain/Billing/Flowers/FlowersInvoiceItem.cs)

**Belegposition** für Flowers-Belege.

**Properties:**

| Property | Typ | Beschreibung |
|----------|-----|--------------|
| `Number` | `int` | Positionsnummer |
| `Amount` | `float` | Betrag |
| `Annotation` | `string` | Anmerkung |
| `Tax` | `int` | Steuersatz (%) |
| `Invoice` | `FlowersInvoice` | Parent-Beleg |
| `ProjectTaskId` | `TypedObjectId<IProjectTask>` | Projektvorgang |
| `ThirdPartyCostItem` | `ThirdPartyCostItem` | Fremdkosten-Position |

#### 2.3.3 ThirdPartyCostItem

**Datei:** [Barbuda.Core/src/Domain/Billing/Flowers/ThirdPartyCostItem.cs](Barbuda.Core/src/Domain/Billing/Flowers/ThirdPartyCostItem.cs)

**Fremdkostenposition** - repräsentiert Kosten von Drittanbietern, die einem Projektvorgang zugeordnet werden.

ThirdPartyCostItem wird im Kontext von Flowers-Belegen verwendet, um Fremdkosten (z.B. externe Dienstleistungen, Material von Subunternehmern) separat von der Hauptbelegposition zu erfassen und einem spezifischen Projektvorgang zuzuordnen.

**Properties:**

| Property | Typ | Beschreibung |
|----------|-----|--------------|
| `Amount` | `float` | Betrag der Fremdkostenposition |
| `Name` | `string` | Bezeichnung der Fremdkostenposition |
| `ProjectTaskId` | `TypedObjectId<IProjectTask>` | Zugeordneter Projektvorgang |

**Beziehung zu FlowersInvoiceItem:**

Ein `FlowersInvoiceItem` kann optional ein `ThirdPartyCostItem` referenzieren.
Dies ermöglicht die Unterscheidung zwischen:
- Regulären Belegpositionen (nur `FlowersInvoiceItem` mit eigenem `ProjectTaskId`)
- Fremdkostenpositionen (zusätzlich `ThirdPartyCostItem` mit separatem `ProjectTaskId`)

Die doppelte `ProjectTaskId`-Referenz (sowohl in `FlowersInvoiceItem` als auch in `ThirdPartyCostItem`) erlaubt unterschiedliche Zuordnungen: Die Hauptposition kann einem anderen Projektvorgang zugeordnet sein als die Fremdkosten.


### 2.5 Service-Layer

```mermaid
graph LR
    subgraph "API-Layer"
        BC1[BillingApiController V1<br/>Barbuda.Web]
        BC3[BillingApiController V3<br/>Barbuda.WebApi]
        FC[FlowersInvoiceApiController V3]
    end

    subgraph "Service-Layer"
        BS[BillingService]
        FIS[FlowersInvoiceService]
        PS[ProjectService]
        RS[ResourceService]
        DS[DocumentService]
    end

    subgraph "External Connectors"
        PC[ProjectConnector]
        BPC[BusinessPartnerConnector]
        SEC[SageInvoiceExportConnector]
    end

    BC1 --> BS
    BC3 --> BS
    FC --> FIS

    BS --> PS
    BS --> RS
    BS --> DS
    BS --> PC
    BS --> BPC
    BS --> SEC

    FIS --> PS
```

#### 2.5.1 IBillingService / BillingService

**Interface:** [Barbuda.Core/src/Service/IBillingService.cs](Barbuda.Core/src/Service/IBillingService.cs)
**Implementierung:** [Barbuda.Core/src/Service/Implementation/BillingService.cs](Barbuda.Core/src/Service/Implementation/BillingService.cs)

**Zentrale Service-Klasse** für alle Legacy-Beleg-Operationen.
Implementiert die gesamte Geschäftslogik für das Legacy-System.

Der `FlowersInvoiceService` nutzt den `BillingService` **nicht**.
Die beiden Services sind vollständig unabhängig voneinander (Quelle: `FlowersInvoiceService.cs` - keine Property oder Dependency auf `IBillingService`)

**Hauptfunktionen:**

**A) CRUD-Operationen:**

```csharp
// Beleg erstellen
void CreateInvoice(Invoice invoice)

// Beleg aus PDF erstellen (inkl. Dateiverschiebung)
void CreateInvoiceFromPdf(Invoice invoice)

// Beleg aktualisieren
Invoice UpdateInvoice(Invoice invoice)

// Beleg löschen (via IDomainEntityWithIdService)
void Delete(Invoice invoice)
```

**Erklärung der Create-Methoden:**

Die beiden Create-Methoden unterscheiden sich in ihrer Funktion:

1. **`CreateInvoice(Invoice invoice)`** (Quelle: `BillingService.cs`, Zeile 226-231):
   Diese Methode speichert ein bereits vollständig erstelltes Invoice-Objekt in der Datenbank.
   Das Invoice-Objekt wird im Controller aus dem API-Request (InvoiceModel) erstellt und enthält bereits alle Daten.
   Die Methode ruft lediglich `InvoiceDao.Save(invoice)` auf, um das transiente Objekt zu persistieren.

2. **`CreateInvoiceFromPdf(Invoice invoice)`** (Quelle: `BillingService.cs`, Zeile 236-251):
   Diese Methode ist für die Ersterfassung eines Belegs aus einer PDF-Datei gedacht.
   Zusätzlich zur Persistierung führt sie folgende Schritte aus:
   - Verschiebt die PDF-Datei vom Inbox-Verzeichnis ins Archiv-Verzeichnis (`InvoiceDirectory/{Jahr}/{Monat}/`)
   - Verschiebt die zugehörige PNG-Datei ebenfalls
   - Aktualisiert den `ImagePath` des Invoices auf den neuen Speicherort
   - Ruft dann `CreateInvoice(invoice)` auf

**`UpdateInvoice(Invoice invoice)`** (Quelle: `BillingService.cs`, Zeile 618-625):
Das übergebene Invoice-Objekt ist ein bereits persistiertes Objekt, das aus der Datenbank geladen und im Controller modifiziert wurde.
Die Methode ruft `InvoiceDao.Save(invoice)` auf, was bei NHibernate sowohl für neue als auch für existierende Objekte funktioniert (Merge-Semantik).
Bei einem existierenden Objekt werden die Änderungen in die Datenbank geschrieben.
Die Cascade-Einstellung sorgt dafür, dass auch geänderte Positionen und Subpositionen automatisch gespeichert werden

**B) Suchen und Filtern:**

```csharp
// Suche mit Filtern
IList<Invoice> Find(bool closed, string searchString,
                    int? year, int? month,
                    TypedObjectId<IResource> verifierId = null)

// Duplikate finden (nach Nummer und Datum)
IList<Invoice> FindDuplicates(string invoiceNumber, DateTime invoiceDate)

// Duplikate finden (nach Betrag und Kreditor)
IList<Invoice> FindDuplicates(decimal invoiceTotal, ObjectId creditorId)

// Alle Belege abrufen
IList<Invoice> GetAllInvoices()

// Belege in Prüfung
IList<Invoice> GetAllInvoicesInVerification()

// Belege für bestimmten Prüfer
IList<Invoice> GetAllInvoicesForVerification(IResource verifierResource)

// Vollständig geprüfte Belege
IList<Invoice> GetAllVerifiedInvoices()

// Exportierte Belege
IList<Invoice> GetExported(int? year, int? month)
```

**Duplikat-Regeln:**

Das System verwendet zwei unabhängige Duplikat-Prüfungen (Quelle: `BillingService.cs`, Zeilen 295-313 und 560-580):

1. **Nach Rechnungsnummer und Rechnungsdatum** (`FindDuplicates(string invoiceNumber, DateTime invoiceDate)`):
   Ein Beleg gilt als Duplikat, wenn **exakt** die gleiche Rechnungsnummer **und** das gleiche Rechnungsdatum bereits existieren.
   Diese Prüfung erfolgt über `InvoiceDao.FindDuplicates()`.

2. **Nach Betrag und Kreditor** (`FindDuplicates(decimal invoiceTotal, ObjectId creditorId)`):
   Ein Beleg gilt als Duplikat, wenn **exakt** der gleiche Bruttobetrag (InvoiceTotal) **und** der gleiche Kreditor bereits existieren.

Die Duplikatsprüfung erzeugt nur eine **Warnung** im Frontend und verhindert das Speichern **nicht**.
Der Benutzer kann die Warnung ignorieren und den Beleg trotzdem erfassen

**C) PDF/PNG-Verarbeitung:**

```csharp
// PDF zu PNG konvertieren
string CreatePngByPdf(string pdfFilename)

// PNG abrufen oder erstellen
MemoryStream GetOrCreatePng(string pdfFileName)

// Beleg-Bild abrufen
MemoryStream GetInvoiceImage(Guid invoiceId)

// Beleg-PDF abrufen
MemoryStream GetInvoicePdf(Guid invoiceId)

// PDF und PNG löschen
void RemovePdfAndPng(string pdfFilename)
```

**D) Export-Funktionalität:**

```csharp
// CSV-Export für Sage erstellen
MemoryStream CreateCsvExportMemoryStream(
    IEnumerable<Invoice> invoices, string creator)

// Dokumente in Sage anlegen
void CreateDocuments(Invoice invoice, string creator)

// Referenznummer generieren
string GetReferenceNumber()  // Format: "YYYY-MM NNNNN"
```


**E) Weitere Funktionen:**

```csharp
// Nicht erfasste Belege im Inbox-Verzeichnis
IList<KeyValuePair<string, DateTime>> GetUnprocessedInvoices()

// Nachfolger-Beleg abrufen
Invoice GetSuccessor(int successorId)

// Existenz prüfen
bool InvoiceExists(string invoiceNumber, DateTime invoiceDate)
bool InvoiceExists(decimal invoiceTotal, ObjectId creditorId)
```

**Wichtige Implementierungsdetails:**

**1. CSV-Export-Logik** (Zeile 127-153):

Der CSV-Export erstellt eine Sage-kompatible Datei mit folgenden Spalten (Tab-getrennt, UTF-8-kodiert):

| Spalte | Datentyp | Beschreibung | Beispielwert |
|--------|----------|--------------|--------------|
| Buchungsdatum | `string` (dd-MMM-yy) | Erfassungsdatum des Belegs | `15-Jan-25` |
| Belegdatum | `string` (dd-MMM-yy) | Rechnungsdatum | `10-Jan-25` |
| Belegnummer1 | `string` | Interne Referenznummer | `2025-01 00042` |
| OP-Nummer | `string` | Rechnungsnummer des Lieferanten (in Anführungszeichen) | `"RE-2025-001"` |
| Buchungstext | `string` | Buchungstext der Position (in Anführungszeichen) | `"Wartungskosten"` |
| Sollkonto | `string` | Kontennummer Sollseite | `0815` |
| Habenkonto | `string` | Kontennummer Habenseite | `70001` |
| UmsatzEigenwährung | `decimal` | Bruttobetrag in EUR (bei Fremdwährung umgerechnet) | `1190.00` |
| Währung | `string` | ISO-Währungscode | `EUR` |
| Umsatz | `decimal` | Bruttobetrag in Originalwährung | `1190.00` |
| KostenstelleSoll | `string` | Kostenstellen-ID (nur bei Rechnung/Debit) | `1001` |
| KostenstelleHaben | `string` | Kostenstellen-ID (nur bei Gutschrift/Credit) | `` |
| KostenträgerSoll | `string` | Kostenträger-ID (nur bei Rechnung/Debit) | `610001234` |
| KostenträgerHaben | `string` | Kostenträger-ID (nur bei Gutschrift/Credit) | `` |
| Steuerbetrag | `decimal` | Berechneter Steuerbetrag (inkl. Rundungsausgleich) | `190.00` |
| Steuercode | `int` | Steuercode aus Sage | `101` |
| Steuerart | `string` | VS/VH (Vorsteuer) oder US/UH (Umsatzsteuer) | `VS` |


Das csv ist tabulatorgetrennt (hier für markdown mit "|"). Beispielhafte CSV-Datei (original):

| Buchungsdatum | Belegdatum | Belegnummer1 | OP-Nummer | Buchungstext | Sollkonto | Habenkonto | UmsatzEigenwährung | Währung | Umsatz | KostenstelleSoll | KostenstelleHaben | KostenträgerSoll | KostenträgerHaben | Steuerbetrag | Steuercode | Steuerart |
| ---------|------------|---------------|-----------|--------------|-----------|------------|--------------------|---------|--------|------------------|-------------------|------------------|-------------------|--------------|------------|-----------|
| 12-Nov-25 | 11-Nov-25 | 2025-12 00001 | "157966716906" | "DB Ticket Korbinian 11.11.25 DD-MUC" | 0666300 | 72219 | 76.40 | EUR | 76.40 | 520003005 |  | 610000000 |  | 5.00 | 2 | VS |
| 21-Nov-25 | 15-Nov-25 | 2025-12 00002 | "1.08.0324206 2025" | "Verkehrsrechtsschutz 13 PKW" | 0146700 | 71359 | 725.92 | EUR | 725.92 | 599000006 |  | 610000000 |  | 0.00 | 0 | VS |
| 21-Nov-25 | 18-Nov-25 | 2025-12 00003 | "111730320" | "Strafzettel Matthes Winkler 21.10.25" | 0134000 | 71428 | 20.00 | EUR | 20.00 | 520005000 |  | 622045600 |  | 0.00 | 0 | VS |


**Dateiname und Download-Verhalten:**

Der CSV-Export wird als **Browser-Download** bereitgestellt (Quelle: `BillingApiController.cs`, Methode `GetInvoiceCsv()`, Zeilen 615-637):

- **Dateiname:** `{aktuelles Datum}.csv` im Format `yyyy-MM-dd.csv` (z.B. `2025-01-15.csv`)
- **Content-Type:** `application/octet-stream`
- **Content-Disposition:** `attachment` (erzwingt Download statt Anzeige im Browser)
- **Kodierung:** UTF-8

Der Benutzer erhält die Datei direkt als Download im Browser.
Die CSV-Datei wird **nicht** auf dem Server gespeichert, sondern als MemoryStream generiert und direkt an den Client gesendet.
Der manuelle Import in Sage erfolgt durch den Benutzer nach dem Download.

**Besonderheiten:**
- Automatische Referenznummern-Vergabe (wenn leer)
- Rundungsdifferenzen werden über Steuerbetrag ausgeglichen (max. 1 Cent pro Position)
- Währungsumrechnung bei Fremdwährungen
- Steuerart-Ermittlung: VS/VH (Vorsteuer) oder US/UH (Umsatzsteuer)

**2. Storno-Logik** (Zeile 640-713):

Beim Storno wird eine negative Buchung erstellt:
- Soll-/Haben-Konten werden getauscht
- InvoiceType wird invertiert (Debit ↔ Credit)
- Suffix "S" wird an die Referenznummer der **neuen Storno-Buchung** angehängt (Quelle: `Invoice.cs`, Zeile 319: `successor.ReferenceNumber += ReferenceNumber + "S"`)
- Der **Original-Beleg bleibt unverändert** (keine Statusänderung)
- Die **neue Storno-Buchung** erhält:
  - `IsCancellation = true`
  - `IsClosed = false` (muss erneut geprüft und exportiert werden)
  - Invertierter `InvoiceType`

**3. Impersonation** (Zeile 91-99):

Für Dateizugriffe auf Netzwerk-Shares wird Impersonation verwendet:
```csharp
ImpersonationService.DoWork(() => {
    // Dateioperationen mit Service-Account-Rechten
});
```

**4. PDF-zu-PNG-Konvertierung** (Zeile 261-279):

Verwendet PdfConverter-Klasse:
- Konfigurierbare Auflösung (pdfWidth, pdfHeight)
- Default: 768 x 1024 Pixel
- PNG wird im Inbox-Verzeichnis erstellt

**5. Dokument-Verlinkung in Sage** (Zeile 160-221):

Für jede Subposition mit ProjectTask wird ein Dokument in Sage angelegt:
- XML-Metadaten mit Projektnummer und Beschreibung
- Link zur Barbuda-Belegansicht
- Ermöglicht Navigation von Sage zu Barbuda
**Erklärung der Dokument-Verlinkung:**

Beim CSV-Export wird für jede Subposition mit Projektvorgang-Zuordnung ein Dokument-Eintrag in Barbuda erstellt (Quelle: `BillingService.cs`, Methode `CreateDocuments()`, Zeilen 160-221).
Das "Dokument" ist kein physisches Dokument, sondern ein Metadaten-Eintrag (Link-Dokument vom Typ `DocumentType.Linked`), der die Verbindung zwischen Sage-Projektvorgang und Barbuda-Beleg herstellt

**Zweck:**
Die Verlinkung ermöglicht es, aus dem Sage-System heraus direkt zum entsprechenden Beleg in Barbuda zu navigieren.
Wenn ein Benutzer in Sage einen Projektvorgang betrachtet, kann er über den hinterlegten Link den zugehörigen Eingangsbeleg in Barbuda öffnen.

**Technische Umsetzung:**

1. Für jede Subposition mit `ProjectTaskId` wird ein `DocumentDto` erstellt
2. Das Dokument enthält:
   - **Link**: URL zur Barbuda-Belegansicht (z.B. `localhost:1338/Billing?show=c9604c77-...`)
   - **XML-Metadaten**: Projektnummer, Beschreibung mit Kreditor, Referenznummer und Betrag
   - **Referenztyp**: `IProjectTask` mit der entsprechenden ID
3. Der `DocumentService.CreateDocumentEntry(documentDto)` speichert den Eintrag

**Einschränkung auf Subpositionen mit Projektvorgang:**

Die Dokument-Verlinkung findet **ausschließlich für Subpositionen** statt, und auch nur dann, wenn eine `ProjectTaskId` zugewiesen ist (Quelle: `BillingService.cs`, Zeilen 169-219).

#### 2.5.2 FlowersInvoiceService

**Interface:** [Barbuda.Core/src/Service/Implementation/Billing/Flowers/IFlowersInvoiceService.cs](Barbuda.Core/src/Service/Implementation/Billing/Flowers/IFlowersInvoiceService.cs)
**Implementierung:** [Barbuda.Core/src/Service/Implementation/Billing/Flowers/FlowersInvoiceService.cs](Barbuda.Core/src/Service/Implementation/Billing/Flowers/FlowersInvoiceService.cs)

**Service für Flowers-Belege** (externe API-Integration).

**Hauptfunktionen:**

- CRUD-Operationen für FlowersInvoice und FlowersInvoiceItem

Der `FlowersInvoiceService` empfängt Daten, die vom externen Flowers über den `FlowersInvoiceApiController` gesendet werden.
Die Flowers-API ruft Barbuda auf und übergibt Beleg-Daten, die dann in der Barbuda-Datenbank gespeichert werden.

**Kein Prüf-Workflow:**
Für Flowers-Belege existiert **kein Prüfer-Workflow**.
Die Klassen `FlowersInvoice` und `FlowersInvoiceItem` haben keine `IsVerified`-Property oder ähnliche Status-Felder.
Der Workflow beschränkt sich auf:

1. Empfang der Belegdaten von der externen Flowers-API
2. Validierung (Duplikatsprüfung nach Belegnummer, Projektvorgang-Existenz)
3. Persistierung in der Datenbank

**Methoden des FlowersInvoiceService** (Quelle: `FlowersInvoiceService.cs`):

| Methode | Beschreibung |
|---------|--------------|
| `CreateFlowersInvoice()` | Erstellt Beleg mit Positionen, prüft Duplikate |
| `CreateFlowersInvoiceItem()` | Erstellt einzelne Position, prüft Projektvorgang-Existenz |
| `UpdateFlowersInvoice()` | Aktualisiert Beleg |
| `UpdateFlowersInvoiceItem()` | Aktualisiert Position |
| `DeleteFlowersInvoice()` | Löscht Beleg inkl. aller Positionen |
| `GetFlowersInvoicesByCostUnit()` | Sucht Belege nach Kostenträger |
| `GetFlowersInvoiceItemsByProjectId()` | Sucht Positionen nach Projekt |

### 2.6 Data Access Layer (DAOs)

#### 2.6.1 IInvoiceDao / InvoiceDao

**Interface:** [Barbuda.Core/src/Persistence/IInvoiceDao.cs](Barbuda.Core/src/Persistence/IInvoiceDao.cs)
**Implementierung:** [Barbuda.Core/src/Persistence/Implementation/InvoiceDao.cs](Barbuda.Core/src/Persistence/Implementation/InvoiceDao.cs)

**DAO-Pattern** für Datenbankzugriff auf Invoice-Entitäten.

```

**NHibernate-Query-Beispiele:**

**Belege in Prüfung** (nicht abgeschlossen, nicht gelöscht, mit Positionen):
```csharp
return Session.CreateCriteria<Invoice>()
    .Add(Restrictions.Eq("IsClosed", false))
    .Add(Restrictions.Eq("IsDeleted", false))
    .Add(Restrictions.IsNotEmpty("InvoicePositions"))
    .List<Invoice>();
```

**Belege für Prüfer** (mit ungeprüften Positionen):
```csharp
return Session.CreateCriteria<Invoice>()
    .CreateAlias("InvoicePositions", "pos")
    .Add(Restrictions.Eq("pos.VerifierResourceId", verifierId))
    .Add(Restrictions.Eq("pos.IsVerified", false))
    .Add(Restrictions.Eq("IsClosed", false))
    .SetResultTransformer(Transformers.DistinctRootEntity)
    .List<Invoice>();
```

**Vollständig geprüfte Belege** (alle Positionen geprüft):
```csharp
// Belege ohne ungeprüfte Positionen
DetachedCriteria unverified = DetachedCriteria.For<InvoicePosition>()
    .Add(Restrictions.Eq("IsVerified", false))
    .SetProjection(Projections.Property("Invoice.Id"));

return Session.CreateCriteria<Invoice>()
    .Add(Subqueries.PropertyNotIn("Id", unverified))
    .Add(Restrictions.Eq("IsClosed", false))
    .Add(Restrictions.Eq("IsDeleted", false))
    .Add(Restrictions.IsNotEmpty("InvoicePositions"))
    .List<Invoice>();
```

**Tabellen:**

| Entität | Tabelle | PK | FKs |
|---------|---------|----|----|
| Invoice | tblInvoice | Id | CreatorId, CreditorId, PredecessorId |
| InvoicePosition | tblInvoicePosition | Id | InvoiceId, VerifierResourceId |
| InvoiceSubposition | tblInvoiceSubposition | Id | InvoicePositionId, ProjectTaskId |
| FlowersInvoice | tblFlowersInvoice | Id | - |
| FlowersInvoiceItem | tblFlowersInvoiceItem | Id | FlowersInvoiceId, ProjectTaskId |

**Cascade-Verhalten:** Beim Löschen eines Invoice werden alle Positionen und Subpositionen mitgelöscht
- Invoice → InvoicePosition: `all-delete-orphan`
- InvoicePosition → InvoiceSubposition: `all-delete-orphan`


### 2.7 CronJobs und Benachrichtigungen

#### 2.7.1 BillingEmailNotificationJob

**Datei:** [Barbuda.CronJobs/src/BillingEmailNotificationJob.cs](Barbuda.CronJobs/src/BillingEmailNotificationJob.cs)

**Scheduled Job** zur automatischen E-Mail-Benachrichtigung von Belegprüfern.

**Funktionsweise:**

1. **Intervall:** Konfigurierbar via Cron-Pattern (z.B. täglich 8:00 Uhr)
   ```xml
   <property name="BillingEmailNotificationSendPattern"
             value="0 0 8 ? * MON-FRI" />
   ```

2. **Logik:**
   - Ruft alle Belege in Prüfung ab: `BillingService.GetAllInvoicesInVerification()`
   - Filtert ungeprüfte Positionen: `position.IsVerified == false`
   - Gruppiert nach Prüfern: `verifierResourceId`
   - Versendet eine E-Mail pro Prüfer mit Liste aller offenen Positionen

3. **E-Mail-Inhalt:**
   - Liste aller Belege mit nicht freigegebenen Positionen
   - Kreditor-Name
   - Positionsinformationen
   - Link zur Beleg-Ansicht

**Beispiel-E-Mail:**
```
Subject: Sie wurden als Prüfer für 3 Belege zugewiesen
Hallo Ralph Engelmann,
Du musst heute 3 Rechnungspositionen freigeben. Bevor Du das nicht gemacht hast, wird keine Zahlung und Buchung vorgenommen. Sei fair und erledige es zeitnah!
Rechnungen:
•	Github 17.10.25 Dan von Lieferant einer Position im Wert von 10,00000
•	Github 17.11.25 Dan von Lieferant einer Position im Wert von 10,00000
•	Github 29.11.25 Ral von Lieferant einer Position im Wert von 10,00000
Nutze die Webanwendung unter https://barbuda.ad.queo.org/queo-gmbh/barbuda.web/Billing um zur Rechnungsfreigabe zu gelangen.
```

_Im Projekt `Barbuda.CronJobs` existieren weitere Jobs, aber **keiner davon ist für die Belegverwaltung relevant**_

## 3. API-Layer

### 3.1 Überblick

Das Beleg-Management bietet zwei API-Versionen:
**Zuordnung der APIs zu den Systemen:**

Beide `BillingApiController` (V1 und V3) gehören zum **Legacy-System** und arbeiten mit dem `BillingService`.
Die **Flowers-API** ist separat im `FlowersInvoiceApiController` (V3) implementiert.

**API-Trennung im Code:**

Die Trennung ist klar im Code erkennbar:

- **V1 API** (`Barbuda.Web/Controllers/Api/V1/BillingApiController.cs`): Hauptsächlich vom AngularJS-Frontend genutzt, enthält alle CRUD-Operationen, Export, Storno und Prüfer-Workflow
- **V3 API** (`Barbuda.WebApi/Controllers/Api/V3/BillingApiController.cs`): Erweiterte API, enthält derzeit nur `GetInvoicePdf()` und `GetProjectInvoicePositions()`. Der Kommentar im Code (Zeile 22-23) besagt: "Soll langfristig den BillingApiController von Api V1 ersetzen !"
- **Flowers V3 API** (`Barbuda.WebApi/Controllers/Api/V3/Billing/FlowersInvoiceApiController.cs`): Separate API für Flowers-Belege

**Workflow-Durchführung:**

Die Freigabe-Workflows laufen ausschließlich über die **V1 API**.
Das AngularJS-Frontend nutzt primär die V1-Endpunkte für:

- Beleg-Erfassung (`POST /api/Billing/invoices`)
- Beleg-Aktualisierung inkl. Prüfer-Freigabe (`POST /api/Billing/UpdateInvoice`)
- CSV-Export (`POST /api/Billing/GetInvoiceCsv`)
- Storno (`POST /api/Billing/CreateCancellation`)

1. **V1 API:** Legacy-API in [Barbuda.Web/Controllers/Api/V1/](Barbuda.Web/Controllers/Api/V1/)
2. **V3 API:** Moderne API in [Barbuda.WebApi/Controllers/Api/V3/](Barbuda.WebApi/Controllers/Api/V3/)

**Hauptcontroller:**
- `BillingApiController` (V1 + V3) - Haupt-API für Belege
- `FlowersInvoiceApiController` (V3) - Flowers-System
- `InvoiceApiController` (V3) - Zusätzliche Invoice-Operationen
- `InvoiceDistributionApiController` (V3) - Verteilungslogik (Projektrechnungen)

### 3.2 BillingApiController (V1)

**Datei:** [Barbuda.Web/Controllers/Api/V1/BillingApiController.cs](Barbuda.Web/Controllers/Api/V1/BillingApiController.cs)

**Base URL:** `/api/Billing`

**Hauptendpunkte:**

#### 3.2.1 CRUD-Operationen

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| POST | `/invoices` | Neuen Beleg erstellen |
| POST | `/UpdateInvoice` | Beleg aktualisieren |
| GET | `/invoices/{invoiceId}` | Beleg abrufen |
| DELETE | `/invoices/{invoiceId}/` | Beleg löschen |
| DELETE | `/invoices/file/{invoiceFilename}/` | PDF/PNG-Datei löschen |

**Beispiel: Beleg erstellen**

```http
POST /api/Billing/invoices
Content-Type: application/json

{
    "invoiceNumber": "RE-2025-001",
    "invoiceDate": "2025-01-15",
    "acquisitionDate": "2025-01-15",
    "invoiceTotal": 1250.50,
    "invoiceNet": 1050.00,
    "invoiceText": "Wartungsrechnung",
    "currency": {
        "isoCode": "EUR"
    },
    "invoiceType": "Debit",
    "exchangeRate": 1.0,
    "imagePath": "RE-2025-001.pdf",
    "creditor": {
        "id": "IBusinessPartner#70001"
    },
    "positions": [
        {
            "positionNumber": "1",
            "total": 1050.00,
            "tax": 19,
            "taxCode": 101,
            "yStart": 200,
            "yEnd": 250,
            "accountDebit": {
                "id": "0815"
            },
            "accountCredit": {
                "id": "70001"
            },
            "verifier": {
                "id": "IResource#123"
            },
            "subPositions": [
                {
                    "subPositionNumber": 1,
                    "subTotal": 1050.00,
                    "projectTask": {
                        "id": "IProjectTask#456"
                    },
                    "costUnit": {
                        "id": "610001234"
                    }
                }
            ]
        }
    ]
}
```

#### 3.2.2 Suchen und Filtern

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| GET | `/Find/{closed}/{year?}/{month?}/{showOwn?}/{searchString?}` | Belege suchen |
| GET | `/GetUnprocessed` | Nicht erfasste PDFs im Inbox |
| GET | `/GetInVerification` | Belege in Prüfung |
| GET | `/GetAllInvoicesForVerification` | Belege für aktuellen Prüfer |
| GET | `/GetVerified` | Vollständig geprüfte Belege |
| GET | `/invoices/exported/{year?}/{month?}` | Exportierte Belege |

**Beispiel: Belege suchen**

```http
GET /api/Billing/Find/false/2025/01/false/Wartung

Response: 200 OK
[
    {
        "id": "c9604c77-2a21-42da-87a9-e239eb2fbe55",
        "invoiceNumber": "RE-2025-001",
        "creditorName": "Firma XYZ GmbH",
        "invoiceTotal": 1250.50,
        "acquisitionDate": "2025-01-15",
        "referenceNumber": "2025-01 00042",
        "status": "toverify",
        "verifierNames": "Müller, Schmidt"
    }
]
```

#### 3.2.3 Duplikatserkennung

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| GET | `/invoices/duplicates/numberdate/{invoiceNumber}/{invoiceDate}/exists` | Prüft Existenz |
| GET | `/invoices/duplicates/numberdate/{invoiceNumber}/{invoiceDate}` | Liefert Duplikate |
| GET | `/invoices/duplicates/totalcreditor/{invoiceTotal}/{creditorId}/exists` | Prüft Existenz |
| GET | `/invoices/duplicates/totalcreditor/{invoiceTotal}/{creditorId}` | Liefert Duplikate |

**Beispiel:**

```http
GET /api/Billing/invoices/duplicates/numberdate/RE-2025-001/2025-01-15/exists

Response: 200 OK
true
```

#### 3.2.4 Export-Funktionen

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| POST | `/GetInvoiceCsv` | CSV-Export für Sage |
| POST | `/GetInvoiceCsvAndRemove` | CSV-Export + Beleg als gelöscht markieren |
| POST | `/Document` | Dokument in Sage anlegen |

**Beispiel: CSV-Export**

```http
POST /api/Billing/GetInvoiceCsv
Content-Type: application/json

{
    "invoiceIds": [
        "c9604c77-2a21-42da-87a9-e239eb2fbe55",
        "a7503b66-1b10-31ca-98a8-d138dc1abe44"
    ]
}

Response: 200 OK
Content-Type: application/octet-stream
Content-Disposition: attachment; filename="2025-01-15.csv"

Buchungsdatum	Belegdatum	Belegnummer1	OP-Nummer...
15-Jan-25	15-Jan-25	2025-01 00042	"RE-2025-001"...
```

#### 3.2.5 Storno-Funktionen

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| POST | `/CreateCancellation` | Stornobuchung erstellen |
| POST | `/CreateNewFromCancellation` | Neuen Beleg aus Storno erstellen |
| GET | `/GetSuccessor/{invoiceId}` | Nachfolger-Beleg abrufen |

**Beispiel: Stornobuchung**

```http
POST /api/Billing/CreateCancellation
Content-Type: application/json

{
    "id": "c9604c77-2a21-42da-87a9-e239eb2fbe55"
}

Response: 200 OK
{
    "id": "d8715d88-3c32-42eb-a9b0-f240fc2cdf66",
    "invoiceNumber": "RE-2025-001",
    "referenceNumber": "2025-01 00042S",
    "isCancellation": true,
    "predecessor": { ... }
}
```

#### 3.2.6 Hilfsdaten-Endpunkte

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| GET | `/Creditors/{searchString?}` | Kreditoren suchen |
| GET | `/Accounts/{searchString?}` | Konten suchen |
| GET | `/CostUnits/{activeOnly}/{searchStr?}` | Kostenträger suchen |
| GET | `/CostCenters/{searchStr}` | Kostenstellen suchen |
| GET | `/Currencies` | Alle Währungen |
| GET | `/taxCodes` | Alle Steuercodes |

**Beispiel: Kreditoren suchen**

```http
GET /api/Billing/Creditors/Firma

Response: 200 OK
[
    {
        "id": "IBusinessPartner#70001",
        "name": "Firma XYZ GmbH",
        "accountNumber": "70001"
    },
    {
        "id": "IBusinessPartner#70002",
        "name": "Firma ABC AG",
        "accountNumber": "70002"
    }
]
```

#### 3.2.7 PDF/PNG-Endpunkte

| Methode | Route | Beschreibung |
|---------|-------|--------------|
| GET | `/GetPng/{fileName}` | PNG-Vorschau für PDF |
| GET | `/GetInvoiceImage/{invoiceId}` | PNG für Beleg |
| GET | `/invoices/{invoiceId}/pdf` | PDF-Dokument |

**Beispiel:**

```http
GET /api/Billing/GetInvoiceImage/c9604c77-2a21-42da-87a9-e239eb2fbe55

Response: 200 OK
Content-Type: image/png
[Binary PNG data]
```

### 3.3 DTOs und Modelle (V1)

**Datei:** [Barbuda.Web/Models/Api/V1/](Barbuda.Web/Models/Api/V1/)

#### 3.3.1 InvoiceModel

**Hauptmodell** für Belege in der API.

```csharp
public class InvoiceModel {
    public string Id { get; set; }                    // BusinessId (Guid)
    public string InvoiceNumber { get; set; }
    public string ReferenceNumber { get; set; }
    public DateTime InvoiceDate { get; set; }
    public DateTime AcquisitionDate { get; set; }
    public decimal InvoiceTotal { get; set; }
    public decimal InvoiceNet { get; set; }
    public string InvoiceText { get; set; }
    public InvoiceType InvoiceType { get; set; }
    public decimal ExchangeRate { get; set; }
    public bool IsClosed { get; set; }
    public bool IsDeleted { get; set; }
    public bool IsCancellation { get; set; }
    public string ImagePath { get; set; }

    // Navigation
    public ResourceModel Creator { get; set; }
    public CreditorModel Creditor { get; set; }
    public CurrencyModel Currency { get; set; }
    public IList<InvoicePositionModel> InvoicePositionModels { get; set; }
    public InvoiceModel Predecessor { get; set; }
}
```

#### 3.3.2 InvoicePositionModel

```csharp
public class InvoicePositionModel {
    public string Id { get; set; }
    public string PositionNumber { get; set; }
    public decimal Total { get; set; }
    public decimal Tax { get; set; }
    public int TaxCode { get; set; }
    public int YStart { get; set; }
    public int YEnd { get; set; }
    public bool IsVerified { get; set; }
    public string BookingText { get; set; }
    public string AnnotationText { get; set; }

    // Navigation
    public ResourceModel Verifier { get; set; }
    public AccountModel AccountDebit { get; set; }
    public AccountModel AccountCredit { get; set; }
    public IList<InvoiceSubpositionModel> InvoiceSubpositionModels { get; set; }
}
```

#### 3.3.3 InvoiceSubpositionModel

```csharp
public class InvoiceSubpositionModel {
    public string Id { get; set; }
    public int SubPositionNumber { get; set; }
    public decimal SubTotal { get; set; }

    // Navigation
    public ProjectTaskModel ProjectTask { get; set; }
    public CostUnitModel CostUnitModel { get; set; }
    public CostCenterModel CostCenter { get; set; }
}
```

#### 3.3.4 InvoicePreviewModel

**Vereinfachtes Modell** für Listen-Darstellung.

```csharp
public class InvoicePreviewModel {
    public string Id { get; set; }
    public string InvoiceNumber { get; set; }
    public string ReferenceNumber { get; set; }
    public DateTime InvoiceDate { get; set; }
    public DateTime AcquisitionDate { get; set; }
    public decimal InvoiceTotal { get; set; }
    public string CreditorName { get; set; }
    public string VerifierNames { get; set; }      // Komma-separiert
    public IList<string> BookingTexts { get; set; }
    public string Status { get; set; }             // deleted, cancellation, closed, toverify, verified
    public bool IsClosed { get; set; }
    public bool IsDeleted { get; set; }
    public bool IsCancellation { get; set; }
}
```

**Status-Ermittlung:**

```csharp
public string Status {
    get {
        if (IsDeleted) return "deleted";
        if (IsCancellation) return "cancellation";
        if (IsClosed) return "closed";
        if (AllPositionsVerified) return "verified";
        return "toverify";
    }
}
```

### 3.4 V3 API-Unterschiede

**V3 API** bietet erweiterte Funktionalität und modernere DTOs:

**Hauptunterschiede:**
- Separate Controller für Flowers-System
- Verbesserte Error-Handling
- Erweiterte Filteroptionen
- RESTful Routing
- Swagger-Dokumentation

**Neue Controller in V3:**
- `FlowersInvoiceApiController` - Flowers-spezifische Operationen
- `InvoiceDistributionApiController` - Projektrechnungs-Verteilung
- `InvoiceApiController` - Erweiterte Invoice-Funktionen

### 3.5 API-Authentifizierung und Autorisierung

**Authentifizierung:**
- Forms Authentication (ASP.NET)
- Session-basiert
- Cookie: `.ASPXAUTH`

**Autorisierung:**
- Resource-basierte Prüfung: `FindCallingResource()`
- Berechtigungen: `canUserAcquireInvoices`, `canUserVerifyInvoices`
- Spring.NET Security-Integration

**Beispiel im Controller:**

```csharp
[HttpPost]
[Route("invoices")]
public IHttpActionResult CreateInvoice([FromBody] InvoiceModel model) {
    IResource callingResource = FindCallingResource();

    if (callingResource != null) {
        // Benutzer authentifiziert, Operation ausführen
        // ...
        return Ok(model);
    }

    return NotFound();  // Nicht authentifiziert
}
```

### 3.6 Error-Handling

**Standard HTTP-Status-Codes:**

| Code | Bedeutung | Verwendung |
|------|-----------|------------|
| 200 | OK | Erfolgreiche Operation |
| 400 | Bad Request | Ungültige Eingabedaten |
| 404 | Not Found | Beleg nicht gefunden oder nicht authentifiziert |
| 500 | Internal Server Error | Unerwarteter Fehler |

**Error-Response-Format:**

```json
{
    "message": "Eine Rechnung ohne Positionen ist nicht zulässig",
    "exceptionMessage": "...",
    "exceptionType": "System.ArgumentException",
    "stackTrace": "..."
}
```

**Logging:**
- Alle Fehler werden mit Common.Logging geloggt
- Log-Level: Error
- Inkl. Stack-Traces

### 3.7 Real-time Updates (SignalR)

**IMessagingService:**

Das System nutzt SignalR für Echtzeit-Benachrichtigungen:

```csharp
public interface IMessagingService {
    void BroadcastInvoiceUpdated();
}
```

**Events:**
- `InvoiceUpdated` - Wird gefeuert bei:
  - Beleg erstellt
  - Beleg aktualisiert
  - Beleg gelöscht
  - Beleg exportiert

**Frontend-Handling:**

```javascript
notificationService.on('InvoiceUpdated', function() {
    $scope.getInvoices();  // Liste neu laden
});
```

## 4. Frontend (AngularJS)

### 4.1 Modulstruktur

**Hauptverzeichnis:** [Barbuda.Web/Scripts/app/modules/billing/](Barbuda.Web/Scripts/app/modules/billing/)

**Dateien:**
- `billing.controller.js` - Listenansicht-Controller
- `billingacquisition.controller.js` - Erfassungs/Bearbeitungs-Controller
- `billing.directive.js` - Directives für Listenansicht
- `billingacquisition.directive.js` - Directives für Erfassung
- `billing.template.html` - Haupttemplate mit Liste und Detailansicht
- `billingacquisition.template.html` - Modal-Dialog für Erfassung/Bearbeitung
- `billing.service.js` - API-Service

- Real-time Updates
- Hybride Suche (Client + Server)
- Visuelle Positions-Markierung

**Positions-Nummern-Schema:**

- "1"   → Einfache Position
- "1a"  → Aufgeteilte Position (Teil 1)
- "1b"  → Aufgeteilte Position (Teil 2)
- "2"   → Nächste Position

### 4.5 Templates

#### 4.5.1 billing.template.html

**Datei:** [Barbuda.Web/Scripts/app/modules/billing/billing.template.html](Barbuda.Web/Scripts/app/modules/billing/billing.template.html)

**Aufbau:**

```
┌─────────────────────────────────────────────┐
│ Header mit Modus-Auswahl                    │
├─────────────────────────────────────────────┤
│ Filter (Jahr, Monat, Status, Suche)         │
├─────────────────┬───────────────────────────┤
│                 │                           │
│ Beleg-Liste     │  PNG-Vorschau             │
│ (scrollbar)     │  (rechte Seite)           │
│                 │                           │
│ - RE-2025-001   │  [Beleg-Bild]             │
│ - RE-2025-002   │                           │
│ - RE-2025-003   │  Aktionen:                │
│   ...           │  - Bearbeiten             │
│                 │  - Prüfen                 │
│                 │  - Exportieren            │
└─────────────────┴───────────────────────────┘
```

![Belegauswahl](/markdown-assets/img/belegauswahl.png)
![Belegauswahl mit Vorschau](/markdown-assets/img/belegauswahl-vorschau.png)



**Hauptelemente:**

1. **Modus-Auswahl (Dropdown):**

   Ermöglicht dem Benutzer, zwischen verschiedenen Arbeitsmodi zu wechseln:

   - **Belege erfassen:** Zeigt unverarbeitete PDFs aus dem Inbox-Verzeichnis zur Neuerfassung
   - **Belege bearbeiten:** Zeigt bereits erfasste Belege zur Nachbearbeitung
   - **Belege prüfen:** Zeigt Belege, bei denen der aktuelle Benutzer als Prüfer eingetragen ist
   - **Belege exportieren:** Zeigt vollständig geprüfte Belege zum CSV-Export
   - **Alle anzeigen:** Zeigt alle Belege (für Administratoren)

   Die verfügbaren Modi hängen von den Berechtigungen des Benutzers ab.

2. **Filter-Bereich:**

   Ermöglicht das Eingrenzen der angezeigten Belege:

   - **Jahr:** Filterung nach Erfassungsjahr (z.B. 2024, 2025)
   - **Monat:** Filterung nach Erfassungsmonat (Januar bis Dezember)
   - **Status-Checkbox:** "Nur meine Belege" - zeigt nur Belege, bei denen der Benutzer als Prüfer eingetragen ist
   - **Suchfeld:** Freitextsuche in Rechnungsnummer, Kreditor und Betrag

3. **Beleg-Liste (Tabelle):**

   Zeigt die gefilterten Belege als sortierbare Tabelle:

   - **Rechnungsnummer:** Nummer des Lieferanten (z.B. "RE-2025-001")
   - **Kreditor:** Name des Lieferanten
   - **Betrag:** Bruttobetrag in Euro
   - **Erfassungsdatum:** Datum der Erfassung in Barbuda

   Durch Klick auf eine Zeile wird der Beleg in der Vorschau angezeigt.
   Die Tabelle ist sortierbar durch Klick auf die Spaltenüberschriften.

4. **PNG-Vorschau:**

   Zeigt eine Bildvorschau des ausgewählten Belegs (PDF als PNG konvertiert).
   Bei mehrseitigen Belegen werden alle Seiten vertikal zusammengefügt angezeigt.
   Die Vorschau ermöglicht eine schnelle visuelle Kontrolle ohne das PDF öffnen zu müssen.

5. **Aktions-Buttons:**

   Kontextabhängige Schaltflächen für den ausgewählten Beleg:

   - **Bearbeiten:** Öffnet den Beleg zur Bearbeitung (nur für Erfasser)
   - **Prüfen:** Öffnet den Beleg zur Freigabe (nur für zugewiesene Prüfer)
   - **Exportieren:** Startet den CSV-Export für ausgewählte Belege
   - **Stornieren:** Erstellt eine Stornobuchung für den Beleg
   - **Löschen:** Entfernt den Beleg (nur vor Export möglich)

#### 4.5.2 billingacquisition.template.html

**Datei:** [Barbuda.Web/Scripts/app/modules/billing/billingacquisition.template.html](Barbuda.Web/Scripts/app/modules/billing/billingacquisition.template.html)

**Aufbau:**

```
┌─────────────────────────────────────────────┐
│ Modal-Header: Beleg erfassen/bearbeiten     │
├─────────────────┬───────────────────────────┤
│                 │                           │
│ PNG-Vorschau    │  Formular                 │
│ mit Overlays    │  ┌─────────────────────┐  │
│                 │  │ Rechnungsnummer     │  │
│ [Beleg-Bild]    │  │ Datum               │  │
│  ┌────────┐     │  │ Betrag              │  │
│  │Pos 1   │     │  │ Kreditor            │  │
│  └────────┘     │  └─────────────────────┘  │
│  ┌────────┐     │                           │
│  │Pos 2   │     │  Positionen:              │
│  └────────┘     │  ┌─────────────────────┐  │
│                 │  │ Position 1          │  │
│                 │  │ - Konto Soll/Haben  │  │
│                 │  │ - Prüfer            │  │
│                 │  │ - Subpositionen     │  │
│                 │  └─────────────────────┘  │
└─────────────────┴───────────────────────────┘
│ Footer: Speichern | Abbrechen               │
└─────────────────────────────────────────────┘
```

**Hauptelemente:**

1. **Beleg-Kopfdaten (Formular rechts oben):**

   Enthält die Stammdaten des Belegs:

   - **Rechnungsnummer:** Die Nummer vom Lieferanten (z.B. "RE-2025-001"), Pflichtfeld
   - **Rechnungsdatum:** Das Datum auf der Rechnung, Pflichtfeld
   - **Erfassungsdatum:** Wann der Beleg in Barbuda erfasst wurde (Standard: heute)
   - **Kreditor:** Der Lieferant, Auswahl aus Sage-Stammdaten mit Typeahead-Suche
   - **Bruttobetrag:** Gesamtbetrag der Rechnung inkl. Mehrwertsteuer
   - **Nettobetrag:** Betrag ohne Mehrwertsteuer
   - **Währung:** EUR oder Fremdwährung (bei Fremdwährung zusätzlich Wechselkurs)
   - **Belegart:** Rechnung (Debit) oder Gutschrift (Credit)
   - **Anmerkung:** Freitextfeld für zusätzliche Hinweise

   Bei Eingabe von Rechnungsnummer und Datum erfolgt automatisch eine Duplikatsprüfung.

2. **PNG-Vorschau mit Positions-Overlays (linke Seite):**

   Zeigt das Beleg-Bild mit interaktiven Markierungsmöglichkeiten:

   - Der Benutzer kann mit der Maus Bereiche auf dem Beleg markieren (Drag & Drop)
   - Jede Markierung wird als farbiges Overlay dargestellt
   - Die Farbe hilft bei der visuellen Zuordnung zur entsprechenden Position im Formular
   - Bei Klick auf ein Overlay scrollt das Formular zur zugehörigen Position

   Die Markierung speichert nur die Y-Koordinaten (oberer und unterer Rand), um den relevanten Bereich auf dem Beleg zu kennzeichnen.

3. **Positions-Formular (rechts, unterhalb der Kopfdaten):**

   Für jede Rechnungsposition werden folgende Angaben erfasst:

   - **Positionsnummer:** Kennzeichnung der Position (z.B. "1", "1a", "2")
   - **Betrag:** Nettobetrag der Position
   - **Sollkonto:** Aufwandskonto für die Buchung (Typeahead-Suche in Sage-Kontenplan)
   - **Habenkonto:** Gegenkonto für die Buchung
   - **Steuersatz:** Wird oft automatisch aus dem Konto ermittelt
   - **Prüfer:** Der Mitarbeiter, der diese Position freigeben muss (Pflichtfeld)
   - **Buchungstext:** Optionaler Text für die Buchhaltung
   - **Anmerkung:** Interner Kommentar

   Über einen "+"-Button können weitere Positionen hinzugefügt werden.
   Über einen "x"-Button kann eine Position wieder entfernt werden.

4. **Subpositionen (pro Position):**

   Ermöglichen die Aufteilung einer Position auf mehrere Projekte oder Kostenstellen:

   - **Kostenträger:** Zuordnung zu einem Projekt (Typeahead-Suche)
   - **Projektvorgang:** Detailzuordnung innerhalb des Projekts
   - **Kostenstelle:** Alternative oder zusätzliche Zuordnung
   - **Teilbetrag:** Anteil dieser Subposition am Gesamtbetrag der Position

   Die Summe aller Subpositionen muss dem Positionsbetrag entsprechen.
   Über "+"/"-"-Buttons können Subpositionen hinzugefügt/entfernt werden.

5. **Footer-Aktionen:**

   - **Speichern:** Validiert die Eingaben und speichert den Beleg in der Datenbank
   - **Abbrechen:** Schließt den Dialog ohne Speichern

   Bei der Speicherung wird das PDF und PNG ins Archiv-Verzeichnis verschoben.


### 4.5.4 .template.html
//TODO ergänze das Kapitel über das Formular in dem der Prüfer den Beleg freigibt (von der art wie 4.5.2 billingacquisition.template.html)

![Belegfreigabe durch Prüfer](/markdown-assets/img/belegfreigabe-pruefer.png)



---

## 5. Workflows und Geschäftsprozesse

### 5.1 Haupt-Workflow (Legacy-System)

```mermaid
stateDiagram-v2
    [*] --> PDFUpload: PDF im Inbox ablegen
    PDFUpload --> PDFKonvertierung: PDF erkannt
    PDFKonvertierung --> Erfassung: PNG erstellt
    Erfassung --> PositionMarkierung: Beleg gespeichert
    PositionMarkierung --> Zuordnung: Positionen markiert
    Zuordnung --> InPrüfung: Prüfer zugewiesen
    InPrüfung --> Geprüft: Alle Positionen freigegeben
    Geprüft --> Export: CSV-Export ausführen
    Export --> Abgeschlossen: IsClosed = true
    Abgeschlossen --> [*]

    Erfassung --> Gelöscht: PDF fehlerhaft
    InPrüfung --> Bearbeitung: Änderungen nötig
    Bearbeitung --> InPrüfung: Gespeichert
    Abgeschlossen --> Storniert: Stornobuchung
    Storniert --> NeuErfasst: Neu erfassen
```

### 5.2 Erfassungs-Workflow (Detail)

**Schritt 1: PDF-Upload**

1. PDF-Datei wird in `inboxDirectory` abgelegt (z.B. `\\server\share\inbox\`)


2. System scannt Verzeichnis (bei Aufruf von "Erfassen"-Ansicht)
    Der Prozess wird **vom Nutzer über die GUI initiiert**, nicht automatisch durch das System:

    - 2.1. **Nutzer öffnet Erfassen-Ansicht** - Frontend ruft `GET /GetUnprocessed` auf
    - 2.2. **System scannt InboxDirectory** - `BillingService.GetUnprocessedInvoices()` listet alle PDFs im Inbox-Verzeichnis
    - Archiv-Verzeichnis


3. Liste nicht erfasster PDFs wird angezeigt: `billingService.getUnprocessedInvoices()`
Es gibt **keinen automatischen Scan-Mechanismus** (kein CronJob, kein FileSystemWatcher).
Das Verzeichnis wird ausschließlich on-demand gescannt, wenn ein Nutzer die GUI aufruft.


**Schritt 2: PDF-Konvertierung**

1. Benutzer wählt PDF aus (noch kein Datensatz in der DB, sonder nur Datei im Inbox)
2. System konvertiert PDF → PNG: `BillingService.CreatePngByPdf()`
3. Konfigurierbare Auflösung (Default: 768x1024px)
4. PNG wird im selben Verzeichnis erstellt

**Schritt 3: Erfassung (Kopfdaten)**

Modal-Dialog öffnet sich, Benutzer gibt ein:
- Rechnungsnummer (Pflicht)
- Rechnungsdatum (Pflicht)
- Erfassungsdatum (Default: heute)
- Kreditor (Pflicht, Suche via `billingService.getCreditors()`)
- Betrag brutto/netto (Pflicht)
- Währung (Default: EUR)
- Rechnungstyp (Debit/Credit)
- Anmerkungstext (Optional)

**Duplikatsprüfung** erfolgt automatisch:
→ Warnung falls Duplikat gefunden (keine Speichersperre)

Die Duplikatsprüfung ist im Haupt-Workflow wie folgt einzuordnen:

```mermaid
stateDiagram-v2
    [*] --> Erfassung: Benutzer gibt Daten ein
    Erfassung --> Duplikatsprüfung: Rechnungsnr. + Datum eingegeben
    Duplikatsprüfung --> WarnungAnzeigen: Duplikat gefunden
    Duplikatsprüfung --> Speicherung: Kein Duplikat
    WarnungAnzeigen --> Speicherung: Benutzer bestätigt
    WarnungAnzeigen --> Erfassung: Benutzer korrigiert
    Speicherung --> [*]

    note right of WarnungAnzeigen
        Die Warnung verhindert
        die Speicherung NICHT
    end note
```

**Schritt 4: Positions-Markierung**

1. Benutzer markiert Bereiche auf PNG (Y-Koordinaten):
   - Maus-Drag auf PNG-Vorschau
   - YStart und YEnd werden gespeichert
   - Overlay wird farbig dargestellt

2. Position-Splitting (optional):
   - Position "1" kann aufgeteilt werden in "1a", "1b", etc.
   - Jeder Split erhält eigenen X-Bereich auf PNG
   - `position.splitCount` wird berechnet

**Schritt 5: Zuordnung (je Position)**

Für jede Position:
- **Positionsnummer** (z.B. "1", "1a", "2")
- **Betrag** (netto, Pflicht)
- **Sollkonto** (Pflicht, Suche via `billingService.getAccounts()`)
- **Habenkonto** (Pflicht)
- **Steuersatz** und **Steuercode** (wird oft automatisch aus Konto ermittelt)
- **Prüfer** (Pflicht, Auswahl via `resourceService.getAll()`)
- **Buchungstext** (Optional)
- **Anmerkungstext** (Optional)

Für jede **Subposition:**
- **Subpositionsnummer** (fortlaufend)
- **Teilbetrag** (Summe aller Subs = Position.Total)
- **Kostenträger** (Optional, Suche via `billingService.getCostUnits()`)
- **Projektvorgang** (Optional, abhängig von Kostenträger)
- **Kostenstelle** (Optional, Suche via `billingService.getCostCenters()`)

**Schritt 6: Speicherung**

1. Validation:
   - Mindestens eine Position erforderlich
   - Alle Pflichtfelder gefüllt
   - Summe Subpositionen = Position Total

2. API-Call:
   ```javascript
   billingService.createInvoice(invoice)
   → POST /api/Billing/invoices
   ```

3. Backend:
   ```csharp
   BillingService.CreateInvoiceFromPdf(invoice)
   → PDF + PNG werden verschoben nach InvoiceDirectory/{Jahr}/{Monat}/
   → Invoice wird in DB gespeichert
   → IsClosed = false, IsDeleted = false
   ```

4. SignalR-Event:
   ```csharp
   MessagingService.BroadcastInvoiceUpdated()
   → Alle Clients aktualisieren Liste
   ```

### 5.3 Prüf-Workflow

**Auslöser des Prüf-Workflows:**

Der Prüf-Workflow hat **zwei voneinander unabhängige Auslöser** (Quelle: Code-Analyse):

1. **CronJob** (`BillingEmailNotificationJob`): Sendet E-Mail-Benachrichtigungen an Prüfer mit offenen Positionen
2. **Benutzer-initiiert**: Der Prüfer kann die Belegerfassung jederzeit öffnen und seine Positionen prüfen

Der CronJob ist **nicht der Starter des Workflows**, sondern nur ein **Benachrichtigungsmechanismus**.
Die eigentliche Prüfung erfolgt durch den Prüfer in der GUI, der seine Position freigibt (`IsVerified = true`).
Diese Änderung wird über die normale `UpdateInvoice`-API gespeichert (Quelle: `BillingApiController.cs`, Zeile 967-969).

```mermaid
stateDiagram-v2
    [*] --> BelegErfasst: Erfasser speichert Beleg

    state "Benachrichtigung" as Notif {
        CronJob --> PrüferBenachrichtigt: E-Mail senden
    }

    state "Prüfung" as Check {
        PrüferÖffnetGUI --> PositionAnzeigen
        PositionAnzeigen --> PositionFreigeben: Prüfer gibt frei
        PositionFreigeben --> UpdateInvoice: API-Call
    }

    BelegErfasst --> CronJob: täglich 8 Uhr
    PrüferBenachrichtigt --> PrüferÖffnetGUI: Link in E-Mail
    BelegErfasst --> PrüferÖffnetGUI: direkt (ohne E-Mail)

    UpdateInvoice --> [*]
```

**Schritt 1: Prüfer-Benachrichtigung**

1. **CronJob** läuft täglich (z.B. 8:00 Uhr):
   ```csharp
   BillingEmailNotificationJob.ExecuteInternal()
   ```

2. **Abfrage** ungeprüfter Positionen:
   ```csharp
   BillingService.GetAllInvoicesInVerification()
   → Filtert Positionen wo IsVerified = false
   ```

3. **Gruppierung** nach Prüfern:
   ```csharp
   Dictionary<ResourceId, Dictionary<InvoiceNumber, Positions>>
   ```

4. **E-Mail-Versand**:
   ```csharp
   MailMessageService.SendNotificationMailForVerifier(...)
   ```
   - Enthält Liste aller offenen Belege
   - Link zur Barbuda-Anwendung
   - Kreditor und Positionsinformationen

**Schritt 2: Prüfer-Login**

1. Prüfer klickt auf Link in E-Mail oder navigiert zu Barbuda
2. Login mit Active Directory Credentials
3. System prüft Berechtigung: `canUserVerifyInvoices`
4. Standard-Ansicht: "Durch mich zu prüfende Belege"

**Schritt 3: Position freigeben**

1. Prüfer wählt Beleg aus Liste
2. Modal öffnet sich im "Prüfen"-Modus:
   ```javascript
   $rootScope.$emit('verifyInvoice', invoiceId)
   ```

3. **Editierbarkeit** ist eingeschränkt:
   ```javascript
   position.editable = $scope.ui.mode.verifyInvoice &&
       position.verifier.id === $scope.currentUser.id
   ```
   - Nur eigene Positionen editierbar ("eigene Position" bedeutet: Positionen, bei denen der aktuell angemeldete Benutzer als Prüfer (`VerifierResourceId`) eingetragen ist)
   - Andere Positionen read-only

4. Prüfer kann:
   - Position prüfen und Checkbox aktivieren → `IsVerified = true`
   - Bei Bedarf Änderungen vornehmen (Projektvorgang, Kostenträger, etc.)
   - Position ablehnen → Kommentar hinzufügen, nicht freigeben

5. Speichern:
   ```javascript
   billingService.updateInvoice(invoice)
   → POST /api/Billing/UpdateInvoice
   ```

**Schritt 4: Vollständige Freigabe**

Sobald alle Positionen eines Belegs geprüft sind:
- Beleg erscheint in Ansicht "Belege Exportieren"
- Status wechselt zu "verified"
- Erfasser sieht Beleg in "Geprüft"-Liste

### 5.4 Export-Workflow

**Wer führt den Export durch?**

Der Export wird vom **Belegerfasser** durchgeführt, nicht vom Prüfer.
Der Erfasser benötigt die Berechtigung `canUserAcquireInvoices` (Quelle: Frontend prüft `canUserAcquireInvoices` für Export-Buttons).
Der Erfasser wählt aus welche Belege exportiert werden sollen, dh. es werden nicht immer alle Belege exportiert.

```mermaid

**Schritt 1: Auswahl**

1. Erfasser wählt Ansicht "Belege Exportieren"
2. Liste zeigt alle vollständig geprüften Belege: `billingService.getVerified()`
3. Checkboxen zum Auswählen der zu exportierenden Belege

**Schritt 2: CSV-Export**

1. Button "Exportieren" klicken
2. API-Call mit ausgewählten IDs:
   ```javascript
   billingService.getInvoiceCsv({
       invoiceIds: ['guid1', 'guid2', ...]
   })
   ```

3. Backend-Verarbeitung:
   ```csharp
   BillingService.CreateCsvExportMemoryStream(invoices, creator)
   ```

4. **Referenznummer-Vergabe** (falls leer):
   ```csharp
   invoice.SetReferenceNumber(GetReferenceNumber())
   // Format: "2025-01 00042" (Jahr-Monat Laufnummer)
   ```

5. **CSV-Generierung**:
   - Pro Subposition eine Zeile
   - Rundungsdifferenzen werden ausgeglichen
   - Währungsumrechnung bei Fremdwährungen
   - Steuerart-Ermittlung (VS/VH oder US/UH)

6. **Sage-Dokumente erstellen**:
   ```csharp
   BillingService.CreateDocuments(invoice, creator)
   ```
   - Für jede Subposition mit ProjectTask
   - XML-Metadaten mit Link zu Barbuda
   - Dokument wird in Sage angelegt

7. **Beleg abschließen**:
   ```csharp
   invoice.IsClosed = true
   InvoiceDao.Save(invoice)
   ```

**Schritt 3: Sage-Import**

1. CSV-Datei wird heruntergeladen (Filename: "YYYY-MM-DD.csv")
2. CSV wird in Sage importiert:
   - Buchungsdatum, Belegdatum, Belegnummern
   - Soll-/Haben-Konten
   - Kostenträger, Kostenstellen
   - Steuerbeträge, Steuercodes

3. Buchungen werden in Sage verbucht
4. Dokument-Links ermöglichen Navigation zurück zu Barbuda


Ein detailliertes BPMN-Diagramm des Export-Workflows befindet sich in der Datei [BELEG_EXPORT_WORKFLOW.md](BELEG_EXPORT_WORKFLOW.md)

### 5.5 Storno-Workflow

**Szenario:** Beleg wurde fälschlicherweise erfasst oder muss korrigiert werden.

Es gibt zwei verschiedene Funktionen für den Storno-Workflow:
- **Stornieren und neu erfassen:** Erstellt eine Stornobuchung (Negativbeleg) und einen neuen Beleg - Usecase wenn der Beleg anders zugeordnet werden muss
- **Stornieren und löschen:** Entfernt den Beleg komplett (nur vor Export möglich) - Usecase wenn Beleg komplett falsch war

**Stornieren und neu erfassen:**
Es kann nur ein **ganzer Beleg** storniert werden, nicht einzelne Positionen (Quelle: `Invoice.CreateCancellation()` in `Invoice.cs`, Zeile 312-327).
**Stornobuchung erstellen**

1. Beleg in "Alle anzeigen" suchen
2. Beleg auswählen
3. Button "Stornieren und neu erfassen" klicken
4. API-Call:
   ```javascript
   billingService.createCancellation(invoice)
   → POST /api/Billing/CreateCancellation
   ```

5. Backend:
   ```csharp
   Invoice cancellation = invoice.CreateCancellation()
   ```
   - Kopiert Beleg mit allen Positionen
   - Invertiert InvoiceType (Debit ↔ Credit)
   - Tauscht Soll-/Haben-Konten: `ToggleAccounts()`
   - Setzt IsCancellation = true
   - Verlinkt via Predecessor
   - Referenznummer + "S" (z.B. "2025-01 00042S")

6. Storno-Beleg muss ebenfalls geprüft und exportiert werden
   - Erscheint in Prüfer-Listen
   - Workflow wie normaler Beleg

7. Button "Neu Erfassen" erscheint
8. API-Call:
   ```javascript
   billingService.createNewFromCancellation(invoice)
   ```

9. Backend:
   ```csharp
   Invoice newInvoice = Invoice.CreateNewFromCancellation(cancellation)
   ```
   - Kopiert Vorgänger (Original-Beleg)
   - Setzt alle Positionen auf ungeprüft
   - Löscht Referenznummer
   - Verlinkt via Predecessor zur Stornierung

10. Neuer Beleg kann nun korrigiert und erneut exportiert werden - über den normalen Workflow


**Stornieren und löschen:**

Der Endpunkt `/GetInvoiceCsvAndRemove` ist ein spezieller Modus für Korrekturbuchungen:

**Ablauf:**
1. Original-Beleg wird geladen
2. Tiefe Kopie wird erstellt (`Invoice.Copy()`)
3. In der Kopie werden Soll/Haben getauscht (`ToggleAccounts()`)
4. CSV wird mit der Kopie sofort generiert (Negativbuchung für Sage)
5. **Kopie wird aus der Datenbank gelöscht** (`BillingService.Delete(negative)`)
6. **Original-Beleg wird als gelöscht markiert** (`IsDeleted = true`)

**Ergebnis:**
- CSV-Datei enthält die Negativbuchung für Sage
- Negativbuchung existiert NICHT mehr in der Datenbank (wurde nach Export gelöscht)
- Original-Beleg ist als gelöscht markiert und verschwindet aus allen Listen

**Hinweis:** Dies unterscheidet sich von `CreateCancellation()`, bei dem der Original-Beleg **unverändert** bleibt und ein persistenter Storno-Beleg mit `IsCancellation = true` angelegt wird.



### 5.6 Berechtigungsmatrix

| Aktion | Erfasser | Prüfer | Beide Rollen |
|--------|----------|--------|--------------|
| PDF im Inbox sehen | ✅ | ❌ | ✅ |
| Beleg erfassen | ✅ | ❌ | ✅ |
| Alle Belege sehen | ✅ | ❌ | ✅ |
| Beleg bearbeiten (alle Positionen) | ✅ | ❌ | ✅ |
| Eigene Positionen prüfen | ❌ | ✅ | ✅ |
| Fremde Positionen sehen | ❌ | ✅ (read-only) | ✅ |
| Beleg exportieren | ✅ | ❌ | ✅ |
| Beleg löschen | ✅ | ❌ | ✅ |
| Stornobuchung erstellen | ✅ | ❌ | ✅ |
| E-Mail-Benachrichtigungen | ❌ | ✅ | ✅ |



## 6. Technologie-Stack und Konfiguration
_irrelevant für diese Dokumentation_


## 7. Testing
_irrelevant für diese Dokumentation_


## 9. Anhang

### 9.1 Glossar

| Begriff | Bedeutung |
|---------|-----------|
| **Beleg** | Eingangsrechnung (Invoice) |
| **Erfasser** | Benutzer mit Permission "AcquireInvoices" |
| **Prüfer** | Benutzer mit Permission "VerifyInvoices" |
| **Position** | Rechnungsposition mit Buchungskonten |
| **Subposition** | Unterposition mit Projektzuordnung |
| **Kostenträger** | Projekt bzw. CostUnit (z.B. "610001234") |
| **Kostenstelle** | CostCenter (z.B. "4000") |
| **Projektvorgang** | ProjectTask (Arbeitspaket innerhalb Projekt) |
| **Kreditor** | Lieferant (Supplier) |
| **Sage** | ERP-System (Warenwirtschaft) |
| **Flowers** | Externes Rechnungserfassungs-System |
| **Referenznummer** | Interne Belegnummer (z.B. "2025-01 00042") |
| **Stornobuchung** | Negativbuchung zur Korrektur |

## 10 Abgleich Legacy vs Flowers

Verleich der Legacy Barbuda Billing API mit dem Flowers API in Barbuda.

### 10.1 Vergleich Domain-Modelle

#### Klassenübersicht

Die folgende Tabelle zeigt die Gegenüberstellung der Domain-Klassen aus dem Legacy Billing System und dem Flowers System:

| Legacy Billing | Flowers | Konzept | Bemerkung |
|----------------|---------|---------|-----------|
| `Invoice` | `FlowersInvoice` | Beleg/Rechnung | Unterschiedliche Strukturierung |
| `InvoicePosition` | `FlowersInvoiceItem` | Belegposition | Unterschiedliche Granularität |
| `InvoiceSubposition` | - | Unterposition | Kein direktes Äquivalent in Flowers |
| - | `ThirdPartyCostItem` | Fremdkostenposition | Nur in Flowers vorhanden |
| `InvoiceType` (Enum) | - | Rechnungstyp (Debit/Credit) | Flowers kennt keinen expliziten Typ |

**Quelle:** `Barbuda.Core/src/Domain/Billing/` und `Barbuda.Core/src/Domain/Billing/Flowers/`

#### Feldvergleich: Invoice vs FlowersInvoice

Die Felder sind in der Reihenfolge aufgelistet, wie sie in der Legacy-Klasse `Invoice` definiert sind.

| Legacy Invoice (Feld) | Typ (Legacy) | FlowersInvoice (Feld) | Typ (Flowers) | Bemerkung |
|-----------------------|--------------|----------------------|---------------|-----------|
| `_exportDate` | `DateTime?` | - | - | Nur Legacy: Exportdatum |
| `_acquisitionDate` | `DateTime` | - | - | Nur Legacy: Erfassungsdatum |
| `_createDate` | `DateTime` (readonly) | - | - | Nur Legacy: Erstellungsdatum |
| `_creatorId` | `TypedObjectId<IResource>` | - | - | Nur Legacy: Ersteller-Referenz |
| `_creditorId` | `ObjectId` | `_creditorNumber` | `string` | Unterschiedliche Typisierung |
| - | - | `_creditorName` | `string` | Nur Flowers: Kreditorname |
| `_currencyCode` | `string` | `_currencyCode` | `string` | Identisch |
| `_exchangeRate` | `decimal` | - | - | Nur Legacy: Wechselkurs |
| `_imagePath` | `string` | `_link` | `string` | Ähnlich: Pfad/Link zum Dokument |
| `_invoiceDate` | `DateTime` | `_date` | `DateTime` | Äquivalent: Belegdatum |
| `_invoiceNet` | `decimal` | - | - | Nur Legacy: Nettobetrag |
| `_invoiceNumber` | `string` | `_number` | `string` | Äquivalent: Belegnummer |
| `_invoicePositions` | `IList<InvoicePosition>` | - | - | Nur Legacy: Liste intern gehalten |
| `_invoiceText` | `string` | - | - | Nur Legacy: Anmerkungstext |
| `_invoiceTotal` | `decimal` | `_amount` | `float` | Äquivalent: Gesamtbetrag (unterschiedlicher Datentyp) |
| `_invoiceType` | `InvoiceType` (Enum) | - | - | Nur Legacy: Rechnung/Gutschrift |
| `_isCancellation` | `bool` | - | - | Nur Legacy: Stornokennzeichen |
| `_isClosed` | `bool` | - | - | Nur Legacy: Abgeschlossen-Status |
| `_isDeleted` | `bool` | - | - | Nur Legacy: Soft-Delete-Flag |
| `_isScan` | `bool` | - | - | Nur Legacy: Scan-Kennzeichen |
| `_predecessor` | `Invoice` | - | - | Nur Legacy: Vorgänger-Beleg |
| `_referenceNumber` | `string` | - | - | Nur Legacy: Interne Belegnummer |
| - | - | `_billingPeriod` | `string` | Nur Flowers: Abrechnungsperiode |
| - | - | `_costUnit` | `string` | Nur Flowers: Kostenträger auf Kopfebene |

**Quellen:**
- Legacy: `Barbuda.Core/src/Domain/Billing/Invoice.cs`
- Flowers: `Barbuda.Core/src/Domain/Billing/Flowers/FlowersInvoice.cs`

**Wesentliche Unterschiede:**

- **Workflow-Felder:** Die Legacy-API enthält umfangreiche Workflow-Felder (`_isClosed`, `_isDeleted`, `_isCancellation`, `_predecessor`), die im Flowers-Modell fehlen.
  Flowers-Belege werden vermutlich extern verwaltet und in Barbuda nur zur Anzeige vorgehalten.
- **Betragsdatentyp:** Legacy verwendet `decimal` für Beträge, Flowers verwendet `float`.
- **Kreditor:** Legacy referenziert den Kreditor per `ObjectId`, Flowers speichert `_creditorNumber` und `_creditorName` als Strings.
- **Kostenträger:** Im Flowers-Modell ist der Kostenträger (`_costUnit`) auf Kopfebene definiert, im Legacy-Modell wird dies auf Subpositions-Ebene zugeordnet.

#### Feldvergleich: InvoicePosition vs FlowersInvoiceItem

Die Felder sind in der Reihenfolge aufgelistet, wie sie in der Legacy-Klasse `InvoicePosition` definiert sind.

| Legacy InvoicePosition (Feld) | Typ (Legacy) | FlowersInvoiceItem (Feld) | Typ (Flowers) | Bemerkung |
|------------------------------|--------------|---------------------------|---------------|-----------|
| `_invoice` | `Invoice` (readonly) | `_invoice` | `FlowersInvoice` | Äquivalent: Eltern-Beleg |
| `_invoiceSubpositions` | `IList<InvoiceSubposition>` | - | - | Nur Legacy: Unterpositionen |
| `_accountCreditId` | `ObjectId` | - | - | Nur Legacy: Habenkonto |
| `_accountDebitId` | `ObjectId` | - | - | Nur Legacy: Sollkonto |
| `_annotationText` | `string` | `_annotation` | `string` | Äquivalent: Anmerkung |
| `_bookingText` | `string` | - | - | Nur Legacy: Buchungstext |
| `_isVerified` | `bool` | - | - | Nur Legacy: Prüfungsstatus |
| `_positionNumber` | `string` | `_number` | `int` | Äquivalent: Positionsnummer (unterschiedlicher Typ) |
| `_tax` | `decimal` | `_tax` | `int` | Äquivalent: Steuer (unterschiedlicher Typ - decimal vs int) |
| `_taxCode` | `int` | - | - | Nur Legacy: Steuercode |
| `_total` | `decimal` | `_amount` | `float` | Äquivalent: Betrag (unterschiedlicher Typ) |
| `_verifierResourceId` | `TypedObjectId<IResource>` | - | - | Nur Legacy: Prüfer-Referenz |
| `_yEnd` | `int` | - | - | Nur Legacy: PDF-Markierung Ende |
| `_yStart` | `int` | - | - | Nur Legacy: PDF-Markierung Start |
| - | - | `_projectTaskId` | `TypedObjectId<IProjectTask>` | In Flowers auf Positionsebene, in Legacy auf Subpositionsebene |
| - | - | `_thirdPartyCostItem` | `ThirdPartyCostItem` | Nur Flowers: Fremdkostenzuordnung |

**Quellen:**
- Legacy: `Barbuda.Core/src/Domain/Billing/InvoicePosition.cs`
- Flowers: `Barbuda.Core/src/Domain/Billing/Flowers/FlowersInvoiceItem.cs`

**Wesentliche Unterschiede:**

- **Projektvorgang-Zuordnung:** In der Legacy-API wird der `ProjectTaskId` auf der `InvoiceSubposition` zugeordnet, bei Flowers direkt auf dem `FlowersInvoiceItem`.
- **Konten:** Die Legacy-Position hat explizite Soll-/Haben-Konten (`_accountDebitId`, `_accountCreditId`), die im Flowers-Modell fehlen.
- **Prüfworkflow:** Legacy hat Prüfer-Zuordnung (`_verifierResourceId`) und Prüfstatus (`_isVerified`), beides fehlt bei Flowers.
- **PDF-Markierung:** Die Legacy-Position hat visuelle PDF-Koordinaten (`_yStart`, `_yEnd`), die bei Flowers fehlen.
- **Fremdkosten:** Flowers hat eine dedizierte Fremdkostenzuordnung (`_thirdPartyCostItem`).

#### InvoiceSubposition (nur Legacy)

Die `InvoiceSubposition` existiert nur im Legacy-System und hat kein Äquivalent im Flowers-Modell.

| Feld | Typ | Beschreibung |
|------|-----|--------------|
| `_invoicePosition` | `InvoicePosition` (readonly) | Eltern-Position |
| `_costCenterId` | `ObjectId` | Kostenstelle |
| `_costUnitId` | `ObjectId` | Kostenträger |
| `_projectTaskId` | `TypedObjectId<IProjectTask>` | Projektvorgang |
| `_subPositionNumber` | `int` | Unterpositionsnummer |
| `_subTotal` | `decimal` | Teilbetrag |

**Quelle:** `Barbuda.Core/src/Domain/Billing/InvoiceSubposition.cs`

**Bedeutung im Vergleich:**

Die Subposition ermöglicht im Legacy-System die Aufteilung einer Position auf mehrere Kostenträger/Kostenstellen/Projektvorgänge.
Im Flowers-Modell wird die Zuordnung auf Positionsebene (`FlowersInvoiceItem._projectTaskId`) vorgenommen, eine weitere Aufteilung ist dort nicht vorgesehen.

#### ThirdPartyCostItem (nur Flowers)

Die `ThirdPartyCostItem` existiert nur im Flowers-System und hat kein Äquivalent im Legacy-Modell.

| Feld | Typ | Beschreibung |
|------|-----|--------------|
| `_amount` | `float` | Betrag der Fremdkostenposition |
| `_name` | `string` | Name/Bezeichnung |
| `_projectTaskId` | `TypedObjectId<IProjectTask>` | Projektvorgang-Zuordnung |

**Quelle:** `Barbuda.Core/src/Domain/Billing/Flowers/ThirdPartyCostItem.cs`

**Bedeutung:**

Die `ThirdPartyCostItem`-Klasse bildet Fremdkosten ab, die einem Projektvorgang zugeordnet werden.
Eine `FlowersInvoiceItem` kann optional auf eine `ThirdPartyCostItem` verweisen.

#### Zusammenfassung der strukturellen Unterschiede

```
Legacy Billing:                          Flowers:
================                         ========

Invoice (Kopf)                           FlowersInvoice (Kopf)
├── InvoicePosition                      └── (keine eingebettete Liste)
│   ├── InvoiceSubposition
│   ├── InvoiceSubposition               FlowersInvoiceItem (separate Entität)
│   └── ...                              ├── ProjectTaskId (direkt)
└── InvoicePosition                      └── ThirdPartyCostItem (optional)
    └── ...
                                         ThirdPartyCostItem (separate Entität)
```

**Kernunterschiede:**

1. **Hierarchie:** Legacy hat eine dreistufige Hierarchie (Invoice -> Position -> Subposition), Flowers hat eine zweistufige (FlowersInvoice -> FlowersInvoiceItem).

2. **Workflow:** Legacy enthält umfangreiche Workflow-Informationen (Prüfung, Abschluss, Stornierung), Flowers ist primär eine Datenanzeige ohne eigenen Workflow.

3. **Kostenstellenzuordnung:** Legacy trennt Kostenstelle und Kostenträger auf Subpositionsebene, Flowers hat den Kostenträger auf Kopfebene.

4. **Datentypen:** Legacy verwendet durchgehend `decimal` für Beträge, Flowers verwendet `float`.

5. **Fremdkosten:** Nur Flowers hat ein dediziertes Fremdkostenmodell (`ThirdPartyCostItem`).

## 11. Datenquellen

**Tabellenübersicht**

| Entität | Sage-Tabelle | Barbuda-Tabelle | SessionFactory |
|---------|--------------|-----------------|----------------|
| Creditor/Supplier | `KHKKontokorrent` | - | sageSessionFactory |
| GeneralLedgerAccount | `KHKSachkonten` | - | sageSessionFactory |
| CostCenter | `KHKKostenstellen` | - | sageSessionFactory |
| CostUnit | `KHKKostenstellen` | - | sageSessionFactory |
| TaxCode | `KHKSteuercodes` | - | sageSessionFactory |
| Currency | `KHKWaehrungen` | - | sageSessionFactory |
| Invoice | - | `tblInvoice` | barbudaSessionFactory |
| InvoicePosition | - | `tblInvoicePosition` | barbudaSessionFactory |
| InvoiceSubposition | - | `tblInvoiceSubposition` | barbudaSessionFactory |

### 11.1 SQL Queries auf Barbuda Datenbanken

Die Belegerfassung verwendet NHibernate als ORM-Framework.
Die Queries werden als Criteria-API oder direkte Property-Zugriffe formuliert und zur Laufzeit in SQL übersetzt.
Die Daten für die Auswahlfelder stammen aus der Sage-Datenbank (nicht aus der Barbuda-Datenbank).



#### 11.1.7 Belege/Rechnungen (Invoices)

**Hinweis:** Die Invoice-Daten werden in der Barbuda-Datenbank gespeichert, nicht in Sage.

**API-Endpunkt:** `GET /api/Billing/Find/{closed}/{year?}/{month?}/{showOwn?}/{searchString?}`

**Quellcode:** `Barbuda.Core/src/Persistence/Implementation/InvoiceDao.cs.Find(...)`

**Parameter:**
- `closed` (bool): Auch abgeschlossene Belege anzeigen
- `searchString` (string): Suchtext für Rechnungsnummer oder Kreditor
- `year` (int?): Jahr-Filter
- `month` (int?): Monat-Filter
- `verifierId` (TypedObjectId): Optional - Prüfer-Filter

**Query-Logik:**
```csharp
ICriteria criteria = session.CreateCriteria<Invoice>();
Disjunction disjunction = new Disjunction();
disjunction.Add(Restrictions.Like("_invoiceNumber", searchString, MatchMode.Anywhere));
if (creditors != null && creditors.Count > 0) {
    disjunction.Add(Restrictions.In("_creditorId._id", creditors.Select(s => s.CreditorId.Id).ToArray()));
}
criteria.Add(disjunction);

if (!closed) {
    criteria.Add(Restrictions.Eq("_isClosed", false));
}

// Jahr/Monat-Filter für ExportDate oder InvoiceDate
AddYearMonthCriteriaAddAlternative(year, month, criteria);

if (verifierId != null && verifierId.Id != null) {
    ICriteria subCriteria = criteria.CreateAlias("_invoicePositions", "Positions");
    subCriteria.Add(Restrictions.Eq("Positions._verifierResourceId", verifierId));
    subCriteria.SetResultTransformer(Transformers.DistinctRootEntity);
}
```

**Generiertes SQL (approximiert):**
```sql
SELECT DISTINCT inv.*
FROM tblInvoice inv
LEFT JOIN tblInvoicePosition pos ON inv.Id = pos.InvoiceId
WHERE (inv.InvoiceNumber LIKE '%{searchString}%' OR inv.CreditorId IN ({creditorIds}))
  AND inv.IsClosed = 0
  AND ((inv.ExportDate BETWEEN {beginning} AND {end})
       OR (inv.ExportDate IS NULL AND inv.DateOfReceipt BETWEEN {beginning} AND {end}))
  AND pos.VerifierResourceId = {verifierId}
```

---

### 11.2 SQL Queries auf Sage Datenbanken

Die Barbuda-Anwendung greift über NHibernate auf die Sage-Datenbank zu.
Es werden drei Sage-Connectors verwendet, die jeweils über eine eigene SessionFactory (`sageSessionFactory`) auf die Sage-Datenbank zugreifen.

**Besonderheiten**

**Sage-spezifische Datentypen:**

- `SageBoolean`: In Sage werden Boolean-Werte als Integer gespeichert (`-1` = true, `0` = false)
- Kontonummern (`Kto`, `SaKto`, `KstStelle`) sind String-basiert

**Konto-Typen (`KtoArt`):**

Der Sage-Separator unterscheidet verschiedene Kontokorrent-Typen:
- `K` = Kreditor/Lieferant (Supplier)
- `D` = Debitor/Kunde (Customer)

**Projektnummer-Konvertierung:**

Bei Kostenträger-Suche wird das Projektnummer-Format transformiert:
- Eingabe: `P09-1624`
- Transformation: `609162400`
- Logik: `"6" + searchStr.Substring(1).Replace("-", "")`


#### 11.2.1 Kreditoren (Creditors)

**API-Endpunkt:** `GET /api/Billing/Creditors/{searchString?}`

`SupplierDao.FindByNameOrAccountNumber(searchText)`

**Quellcode:** `Barbuda.Connector.Sage.BusinessPartner/src/Persistence/Impl/AccountingWithSeperator.cs`

**Query-Logik:**
```csharp
IList<TEntity> entities = Find(new List<ICriterion> {
    Restrictions.Eq("IsActive", true),
    Restrictions.Eq("SageIstGesperrt", false),
    Restrictions.Eq("SageKtoArt", _accountDefinition.SageSeperator.ToString()),
    Restrictions.Or(
        Restrictions.Like("SageMatchcode", searchText, MatchMode.Anywhere),
        Restrictions.Like("Id", searchText, MatchMode.Start))
}, null);
```

**Generiertes SQL (approximiert):**
```sql
SELECT * FROM KHKKontokorrent
WHERE Aktiv = -1
  AND IstGesperrt = 0
  AND KtoArt = 'K'  -- 'K' = Kreditor/Lieferant
  AND (Matchcode LIKE '%{searchText}%' OR Kto LIKE '{searchText}%')
```

#### 11.2.2 Konten / Kontenplan (Accounts)

**API-Endpunkt:** `GET /api/Billing/Accounts/{searchString?}`

`GeneralLedgerAccountDao.FindByNameOrAccountNumber(searchText)`

**Quellcode:** `Barbuda.Connector.Sage.BusinessPartner/src/Persistence/Impl/AccountingDao.cs`

**Query-Logik:**
```csharp
IList<TEntity> entities = Find(new List<ICriterion> {
    Restrictions.Eq("IsActive", true),
    Restrictions.Or(
        Restrictions.Like("Name", searchText, MatchMode.Anywhere),
        Restrictions.Like("Id", searchText, MatchMode.Start))
}, null);
```

**Generiertes SQL (approximiert):**
```sql
SELECT * FROM KHKSachkonten
WHERE Aktiv = -1
  AND (Bezeichnung LIKE '%{searchText}%' OR SaKto LIKE '{searchText}%')
```

#### 11.2.3 Kostenstellen (Cost Centers)

**API-Endpunkt:** `GET /api/Billing/CostCenters/{searchStr}`

**Quellcode:** `Barbuda.Connector.Sage.BusinessPartner/src/Persistence/Impl/CostCenterDao.FindCostCenters(searchStr)`

**Query-Logik:**
```csharp
ICriteria criteria = session.CreateCriteria<CostCenter>();
Disjunction d = new Disjunction();
if (!string.IsNullOrEmpty(searchStr)) {
    d.Add(Restrictions.Like("Name", searchStr, MatchMode.Anywhere));
}
d.Add(Restrictions.Like("Id", "000", MatchMode.End)); // Hauptkostenstellen immer laden
criteria.Add(d);
```

**Nachbearbeitung im Code:**
```csharp
// Unterkostenstelle immer anzeigen (Id != "...000"),
// Hauptkostenstelle laden, wenn Suchstring im Namen enthalten oder
// Unterkostenstelle mit gleicher Gruppe vorhanden ist
return costCenters.Where(itm => !itm.CostCenterId.Id.EndsWith("000")
    || itm.Name.ToLower().Contains(searchStr.ToLower())
    || (costCenters.Count(cc => cc.GroupId == itm.GroupId) > 1)).ToList();
```

**Generiertes SQL (approximiert):**
```sql
SELECT * FROM KHKKostenstellen
WHERE KstPreset = 'T'
  AND Gruppe IS NOT NULL
  AND Aktiv = -1
  AND (Bezeichnung LIKE '%{searchStr}%' OR KstStelle LIKE '%000')
```

**Mapping-Where-Klausel:** Im `CostCenterMap.cs` ist ein permanenter Filter definiert:
```csharp
Where("KstPreset = 'T' AND Gruppe IS NOT NULL AND Aktiv = -1");
```

#### 11.2.4 Kostenträger (Cost Units)

**API-Endpunkt:** `GET /api/Billing/CostUnits/{activeOnly}/{searchStr?}`

**Quellcode:** `Barbuda.Connector.Sage.BusinessPartner/src/Persistence/Impl/CostUnitDao.FindCostUnits(activeOnly, searchStr)`

**Query-Logik:**
```csharp
ICriteria criteria = session.CreateCriteria<CostUnit>();

if (activeOnly) {
    Disjunction activeOrNull = new Disjunction();
    activeOrNull.Add(Restrictions.Eq(nameof(CostUnit.IsActive), true));
    activeOrNull.Add(Restrictions.IsNull(nameof(CostUnit.IsActive)));
    criteria.Add(activeOrNull);
}

if (!string.IsNullOrEmpty(searchStr)) {
    if (searchStr.All(char.IsNumber)) {
        // Reine Zahlen -> Suche nach ID-Präfix
        criteria.Add(Restrictions.Like(nameof(CostUnit.Id), searchStr, MatchMode.Start));
    }
    else if ((searchStr.Length > 1) && (searchStr.ToUpper()[0] == 'P') && char.IsDigit(searchStr[1])) {
        // Projektnummer-Format (z.B. "P09-1624" -> "609162400")
        searchStr = "6" + searchStr.Substring(1).Replace("-", "");
        criteria.Add(Restrictions.Like(nameof(CostUnit.Id), searchStr, MatchMode.Start));
    }
    else {
        // Textsuche im Namen
        criteria.Add(Restrictions.Like(nameof(CostUnit.Name), searchStr, MatchMode.Anywhere));
    }
}
```

**Generiertes SQL (Varianten):**

Variante 1 - Nur aktive, numerischer Suchstring:
```sql
SELECT * FROM KHKKostenstellen
WHERE (Aktiv = -1 OR Aktiv IS NULL)
  AND KstStelle LIKE '{searchStr}%'
```

Variante 2 - Nur aktive, Projektnummer-Format:
```sql
SELECT * FROM KHKKostenstellen
WHERE (Aktiv = -1 OR Aktiv IS NULL)
  AND KstStelle LIKE '6{transformedSearchStr}%'
```

Variante 3 - Nur aktive, Textsuche:
```sql
SELECT * FROM KHKKostenstellen
WHERE (Aktiv = -1 OR Aktiv IS NULL)
  AND Bezeichnung LIKE '%{searchStr}%'
```

**Zusätzliche Controller-Logik:**
Der Controller filtert bei `activeOnly=true` zusätzlich nach aktiven Projekten:
```csharp
IList<IProject> activeProjects = ProjectService.GetAllActive();
costUnits = costUnits.Where(costUnit =>
    activeProjects.Any(prj => prj.CostUnit == costUnit.CostUnitIdStr)).ToList();
```

#### 11.2.5 Steuercodes (Tax Codes)

**API-Endpunkt:** `GET /api/Billing/taxCodes`

**Query-Art:** NHibernate `TaxCodeDao.GetAll()` (lädt alle Datensätze)

**Generiertes SQL:**
`SELECT * FROM KHKSteuercodes`

#### 11.2.6 Währungen (Currencies)

**API-Endpunkt:** `GET /api/Billing/Currencies`

**Query-Art:** NHibernate `CurrencyDao.GetAll()` (lädt alle Datensätze)

**Generiertes SQL:**
```sql
SELECT * FROM KHKWaehrungen
```
