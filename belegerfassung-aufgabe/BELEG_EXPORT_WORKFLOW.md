# Beleg Export-Workflow (BPMN-Diagramm)

Dieses Dokument enthält ein BPMN-artiges Diagramm des Export-Workflows für Belege im Legacy-System.

## Überblick

Der Export-Workflow umfasst alle Schritte von der Auswahl eines geprüften Belegs bis zum Import in Sage.

## BPMN-Diagramm

```mermaid
flowchart TB
    subgraph "Pool: Belegerfasser"
        Start([Start]) --> SelectView[Ansicht 'Belege Exportieren' wählen]
        SelectView --> ViewVerified[Geprüfte Belege anzeigen]
        ViewVerified --> SelectInvoice{Beleg auswählen?}
        SelectInvoice -->|Einzeln| SelectSingle[Einzelnen Beleg markieren]
        SelectInvoice -->|Mehrere| SelectMultiple[Checkbox: Mehrere Belege]
        SelectSingle --> ExportButton[Button 'CSV exportieren' klicken]
        SelectMultiple --> ExportButton
        ExportButton --> ApiCall[API-Call: GetInvoiceCsv]
    end

    subgraph "Pool: Backend"
        ApiCall --> ValidateAll{Alle Positionen geprüft?}
        ValidateAll -->|Nein| ErrorResponse[Fehler: Ungeprüfte Positionen]
        ValidateAll -->|Ja| GenerateRefNr[Referenznummer generieren<br/>Format: YYYY-MM NNNNN]
        GenerateRefNr --> CreateCSV[CSV-Zeilen erstellen<br/>für jede Subposition]
        CreateCSV --> CalcTax[Steuerbeträge berechnen<br/>Rundungsausgleich]
        CalcTax --> ClosedFlag[IsClosed = true setzen]
        ClosedFlag --> SaveInvoice[Invoice speichern]
        SaveInvoice --> CreateDocs[Dokument-Einträge erstellen<br/>für Sage-Verlinkung]
        CreateDocs --> ReturnCSV[CSV-Stream zurückgeben]
    end

    subgraph "Pool: Belegerfasser (Fortsetzung)"
        ReturnCSV --> Download[CSV-Datei herunterladen<br/>YYYY-MM-DD.csv]
        ErrorResponse --> End1([Ende mit Fehler])
    end

    subgraph "Pool: Sage Administrator"
        Download --> OpenSage[Sage öffnen]
        OpenSage --> ImportCSV[CSV importieren]
        ImportCSV --> VerifyData{Daten korrekt?}
        VerifyData -->|Nein| ManualFix[Manuelle Korrektur]
        ManualFix --> PostBooking
        VerifyData -->|Ja| PostBooking[Buchungen verbuchen]
        PostBooking --> End2([Ende])
    end

    style Start fill:#90EE90
    style End1 fill:#FFB6C1
    style End2 fill:#90EE90
```

## Aktivitäten im Detail

### 1. Auswahl (Belegerfasser)

| Aktivität | Beschreibung |
|-----------|--------------|
| Ansicht wählen | Navigation zu "Belege Exportieren" im Modus-Dropdown |
| Belege anzeigen | `BillingService.GetAllVerifiedInvoices()` liefert geprüfte Belege |
| Auswahl | Einzeln per Klick oder mehrere per Checkbox |

### 2. CSV-Generierung (Backend)

| Aktivität | Beschreibung | Code-Referenz |
|-----------|--------------|---------------|
| Validierung | Prüft `IsVerified` aller Positionen | BillingApiController.cs |
| Referenznummer | `GetReferenceNumber()` generiert Format YYYY-MM NNNNN | BillingService.cs, Zeile 512-521 |
| CSV-Erstellung | `CreateCsvExportMemoryStream()` mit Tab-Separator | BillingService.cs, Zeile 127-153 |
| Steuerberechnung | `CalculateInvoiceTotalDifferenceInCents()` für Rundungsausgleich | BillingService.cs, Zeile 640-651 |
| Abschluss | `IsClosed = true` markiert Beleg als exportiert | BillingService.cs, Zeile 145 |
| Verlinkung | `CreateDocuments()` erstellt Sage-Links | BillingService.cs, Zeile 160-221 |

### 3. Sage-Import (manuell)

| Aktivität | Beschreibung |
|-----------|--------------|
| Download | Browser lädt CSV als "YYYY-MM-DD.csv" |
| Import | Manueller Import in Sage-Buchungsmodul |
| Verbuchung | Buchungen werden in Sage verarbeitet |


## Fehlerszenarien

```mermaid
flowchart LR
    A[Export starten] --> B{Fehlerprüfung}
    B -->|Ungeprüfte Positionen| C[HTTP 400: Bad Request]
    B -->|Beleg nicht gefunden| D[HTTP 404: Not Found]
    B -->|Datei-Fehler| E[HTTP 500: Server Error]
    B -->|Erfolg| F[HTTP 200 + CSV-Stream]
```

---

*Diese Dokumentation wurde aus der Code-Analyse von `BillingService.cs` und `BillingApiController.cs` erstellt.*
