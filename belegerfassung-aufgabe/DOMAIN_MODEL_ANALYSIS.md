# Domain Model Analysis - Barbuda

## Übersicht

Diese Analyse dokumentiert alle Domain-Modelle der Barbuda-Anwendung, aufgeteilt nach Modulen. Für jedes Modul werden die Domain-Klassen, ihre Felder und Beziehungen detailliert beschrieben.

## 1. Barbuda.Core

### Übersicht
Das Core-Modul enthält die zentralen Domain-Modelle der Anwendung, die von allen anderen Modulen verwendet werden. Es definiert die grundlegenden Geschäftsobjekte und Interfaces.

### Domain-Klassen

#### 1.1 Entity (Basisklasse)

**Semantik**: Abstrakte Basisklasse für alle Domain-Entitäten mit BusinessId.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BusinessId | Guid | Nein | Eindeutige Geschäfts-ID |

#### 1.2 User (Security)

**Semantik**: Repräsentiert einen Systembenutzer mit Authentifizierungs- und Profilinformationen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Login | string | Ja | Benutzername |
| PasswordHash | string | Ja | Verschlüsseltes Passwort |
| Salt | string | Ja | Passwort-Salt |
| Email | string | Ja | E-Mail-Adresse |
| Forename | string | Ja | Vorname |
| Lastname | string | Ja | Nachname |
| Company | string | Ja | Firma |
| Division | string | Ja | Abteilung |
| Position | string | Ja | Position |
| Phone | string | Ja | Telefonnummer |
| Street | string | Ja | Straße |
| Zip | string | Ja | Postleitzahl |
| City | string | Ja | Stadt |
| Country | string | Ja | Land |
| IsActive | bool | Nein | Aktiv-Status |
| LastLogin | DateTime? | Ja | Letzter Login |
| LoginCount | int | Nein | Anzahl Logins |
| RegistrationDate | DateTime? | Ja | Registrierungsdatum |
| ConfirmationDate | DateTime? | Ja | Bestätigungsdatum |
| UserToRoleAssociations | IList<UserToRoleAssociation> | Nein | Rollenzuordnungen |
| IsPasswordReset | bool | Nein | Passwort zurückgesetzt |
| PasswordResetCode | Guid | Nein | Code für Passwort-Reset |
| PasswordResetEmailSended | bool | Nein | Reset-Email gesendet |
| PasswordResetEmailSentDate | DateTime? | Ja | Datum Reset-Email |
| ShowHelpHint | bool | Nein | Hilfe-Hinweise anzeigen |
| CurrentRecordedTimeId | ObjectId | Ja | ID des aktuellen Zeiteintrags |
| CurrentUserPresenceId | ObjectId | Ja | ID der aktuellen Anwesenheit (ENTFERNT - existiert nicht im Code) |
| EmailSended | bool | Nein | Email verschickt |
| IsDataPrivacyContractConfirmed | bool | Nein | Datenschutzbestimmungen zugestimmt |
| IsInRegistration | bool | Nein | In Registrierungsphase |
| IsPromotionalUsageConfirmed | bool | Nein | Werbliche Nutzung zugestimmt |
| IsRegisterProVersion | bool | Nein | Pro-Version registriert |
| ModuleField | string | Ja | Modulfeld |
| RegistrationCode | Guid | Nein | Registrierungscode |
| Guid | Guid | Nein | Eindeutige ID (von Entity geerbt) |

#### 1.3 Role (Security)

**Semantik**: Definiert Benutzerrollen mit zugehörigen Berechtigungen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Name | string | Nein | Rollenname |
| RoleEnum | Roles | Nein | Rollen-Enumeration |
| Permissions | IList<Permission> | Nein | Berechtigungen |

#### 1.4 Permission (Security)

**Semantik**: Einzelne Berechtigung im System.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Name | string | Nein | Berechtigungsname |
| Description | string | Ja | Beschreibung |

#### 1.5 UserToRoleAssociation (Security)

**Semantik**: Verknüpfung zwischen Benutzern und Rollen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID (statt User) |
| Role | Role | Nein | Rolle |

#### 1.6 Calendar (Projectplanning)

**Semantik**: Kalender für Projektplanung und Arbeitszeiten.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Name | string | Nein | Kalendername |
| Color | Color | Nein | Kalenderfarbe |
| IsDefault | bool | Nein | Standard-Kalender |

#### 1.7 PlanningItem (Projectplanning)

**Semantik**: Planungselement für Ressourcen- und Projektplanung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Name | string | Ja | Bezeichnung |
| Category | PlanningItemCategory | Nein | Kategorie |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| Effort | double | Nein | Aufwand in Stunden |
| Status | Status | Nein | Status |
| ResourceId | TypedObjectId<IResource> | Ja | Zugewiesene Ressource |
| ProjectId | TypedObjectId<IProject> | Ja | Projekt |
| ProjectTaskId | TypedObjectId<IProjectTask> | Ja | Projektaufgabe |
| ProjectplanTaskId | int? | Ja | Projektplan-Aufgaben-ID |
| CreatorId | TypedObjectId<IResource> | Ja | Ersteller |
| CreationDate | DateTime | Nein | Erstellungsdatum |
| ChangedDate | DateTime | Nein | Änderungsdatum |
| Comment | string | Ja | Kommentar |
| RequiresFeedbackComment | string | Ja | Feedback-Kommentar erforderlich |
| RequiresFeedbackResourceId | TypedObjectId<IResource> | Ja | Feedback von Ressource erforderlich |
| TemporaryBusinessId | Guid? | Ja | Temporäre Geschäfts-ID |
| DailyEffort | double | Nein | Täglicher Aufwand |
| Duration | int | Nein | Dauer in Tagen |
| IssueIds | IList<string> | Nein | Verknüpfte Issues |
| Links | IList<string> | Nein | Verknüpfte Links |
| DeadLine | DateTime? | Ja | Deadline |
| IsFinished | bool | Nein | Abgeschlossen |

#### 1.8 Projectplan (Projectplanning)

**Semantik**: Projektplan mit Versionierung und Status.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Name | string | Ja | Planname |
| ProjectId | TypedObjectId<IProject> | Ja | Projekt |
| ProjectName | string | Ja | Projektname |
| ProjectNumber | string | Ja | Projektnummer |
| Status | Status | Nein | Status |
| CreatorId | TypedObjectId<IResource> | Ja | Ersteller |
| CreationDate | DateTime | Nein | Erstellungsdatum |
| ChangeDate | DateTime | Nein | Änderungsdatum |
| Comment | string | Ja | Kommentar |
| IsAutomaticTimeUnlockActive | bool | Nein | Automatische Zeitfreigabe |

#### 1.9 Invoice (Billing)

**Semantik**: Rechnung mit Positionen für Abrechnung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| InvoiceNumber | string | Ja | Rechnungsnummer |
| InvoiceDate | DateTime | Nein | Rechnungsdatum |
| InvoiceType | InvoiceType | Nein | Rechnungstyp |
| InvoiceNet | decimal | Nein | Nettobetrag |
| InvoiceTotal | decimal | Nein | Gesamtbetrag |
| CurrencyCode | string | Ja | Währungscode |
| ExchangeRate | decimal | Nein | Wechselkurs |
| InvoiceText | string | Ja | Rechnungstext |
| CreatorId | TypedObjectId<IResource> | Ja | Ersteller |
| CreditorId | ObjectId | Ja | Kreditor |
| ReferenceNumber | string | Ja | Referenznummer |
| ImagePath | string | Ja | Bildpfad |
| IsCancellation | bool | Nein | Storno |
| IsClosed | bool | Nein | Geschlossen |
| IsDeleted | bool | Nein | Gelöscht |
| IsScan | bool | Nein | Gescannt |
| InvoicePositions | IList<InvoicePosition> | Nein | Positionen |
| Predecessor | Invoice | Ja | Vorgänger-Rechnung |
| AcquisitionDate | DateTime | Nein | Erfassungsdatum |
| CreateDate | DateTime | Nein | Erstellungsdatum |
| ExportDate | DateTime? | Ja | Exportdatum |

#### 1.10 InvoicePosition (Billing)

**Semantik**: Position einer Rechnung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| PositionNumber | int | Nein | Positionsnummer |
| Description | string | Ja | Beschreibung |
| Quantity | decimal | Nein | Menge |
| UnitPrice | decimal | Nein | Einzelpreis |
| TotalPrice | decimal | Nein | Gesamtpreis |
| Invoice | Invoice | Nein | Rechnung |
| InvoiceSubpositions | IList<InvoiceSubposition> | Nein | Unterpositionen |

#### 1.11 Document (Documents)

**Semantik**: Dokument mit Metadaten und Speicherinformationen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| BusinessId | Guid | Nein | Geschäfts-ID |
| FileName | string | Ja | Dateiname |
| FileSize | long | Nein | Dateigröße |
| DocumentType | DocumentType | Nein | Dokumenttyp |
| Creator | string | Ja | Ersteller |
| CreateDate | DateTime | Nein | Erstellungsdatum |
| RelatedEntityId | string | Ja | Verknüpfte Entität |
| RelatedEntityTypeName | string | Ja | Entitätstyp |
| DocumentMetaData | XmlDocument | Ja | Metadaten |
| SourceFile | string | Ja | Quelldatei |

#### 1.12 WorkingTimeAccountEntry (WorkingTimeAccount)

**Semantik**: Arbeitszeitkonto-Eintrag mit Berechnungen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| ResourceId | TypedObjectId<IResource> | Ja | Ressource |
| EntryType | WorkingTimeAccountEntryType | Nein | Eintragstyp |
| Duration | TimeSpan | Nein | Dauer |
| WorkingTimeToReach | TimeSpan | Nein | Soll-Arbeitszeit |
| RecordedProductiveProjectTime | TimeSpan | Nein | Produktive Zeit |
| ProjectQuotaToReach | decimal | Nein | Soll-Projektquote |
| ProjectQuotaActual | decimal | Nein | Ist-Projektquote |
| CalculationRangeStart | DateTime | Nein | Berechnungsbeginn |
| CalculationRangeEnd | DateTime | Nein | Berechnungsende |
| Comment | string | Ja | Kommentar |
| IsApproved | bool | Nein | Genehmigt |
| CreatedBy | string | Ja | Erstellt von |
| CreatedAt | DateTime | Nein | Erstellungszeitpunkt |
| ChangedBy | string | Ja | Geändert von |
| ChangedAt | DateTime? | Ja | Änderungszeitpunkt |
| AbsenceId | TypedObjectId<IAbsence> | Ja | Abwesenheit |

#### 1.13 Message (Messaging)

**Semantik**: Systemnachricht für Benachrichtigungen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Subject | string | Nein | Betreff |
| Body | string | Ja | Nachrichtentext |
| MessageType | MessageType | Nein | Nachrichtentyp |
| SendDate | DateTime | Nein | Sendedatum |
| RecipientId | TypedObjectId<IResource> | Ja | Empfänger |
| IsRead | bool | Nein | Gelesen |

#### 1.14 SystemInformation

**Semantik**: Systeminformationen und Konfiguration.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Version | string | Nein | Version |
| BuildNumber | string | Ja | Build-Nummer |
| InstallationDate | DateTime | Nein | Installationsdatum |
| LastUpdateDate | DateTime? | Ja | Letztes Update |

#### 1.15 FlowersInvoice (Billing)

**Semantik**: Beleg aus dem Flowers Rechnungserfassungssystem.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Amount | float | Nein | Betrag |
| BillingPeriod | string | Nein | Abrechnungsperiode |
| CostUnit | string | Nein | Kostenträger |
| CreditorName | string | Nein | Kreditorname |
| CreditorNumber | string | Nein | Kreditorennummer |
| CurrencyCode | string | Nein | Währungscode |
| Date | DateTime | Nein | Belegdatum |
| Link | string | Nein | Link zu Flowers |
| Number | string | Nein | Belegnummer |

#### 1.16 FlowersInvoiceItem (Billing)

**Semantik**: Position eines Flowers-Belegs.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| FlowersInvoice | FlowersInvoice | Nein | Zugehöriger Beleg |
| TaxCode | string | Ja | Steuerschlüssel |
| Amount | float | Nein | Betrag |
| Description | string | Ja | Beschreibung |
| CostUnit | string | Ja | Kostenträger |
| CostCenter | string | Ja | Kostenstelle |

#### 1.17 ThirdPartyCostItem (Billing)

**Semantik**: Drittkosten-Position.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Amount | decimal | Nein | Betrag |
| Description | string | Ja | Beschreibung |
| CostType | string | Ja | Kostenart |
| Supplier | string | Ja | Lieferant |
| InvoiceDate | DateTime | Nein | Rechnungsdatum |

#### 1.18 TicketServer (UserSection)

**Semantik**: Konfiguration eines Ticket-Servers (JIRA, YouTrack, etc.).

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Name | string | Nein | Servername |
| Type | TicketServerTypes | Nein | Servertyp |
| Url | string | Nein | Server-URL |
| IsActive | bool | Nein | Aktiv |
| AuthenticationMethod | TicketServerAuthenticationMethods | Nein | Authentifizierungsmethode |
| ApiKey | string | Ja | API-Schlüssel |
| Username | string | Ja | Benutzername |
| Password | string | Ja | Passwort |

#### 1.19 TicketServerUserCredentials (UserSection)

**Semantik**: Benutzer-spezifische Anmeldedaten für Ticket-Server.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| User | User | Nein | Benutzer |
| TicketServer | TicketServer | Nein | Ticket-Server |
| Username | string | Nein | Benutzername |
| PasswordEncrypted | string | Nein | Verschlüsseltes Passwort |
| ApiToken | string | Ja | API-Token |

#### 1.20 TicketProject (UserSection)

**Semantik**: Projekt auf einem Ticket-Server.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| TicketServer | TicketServer | Nein | Ticket-Server |
| ProjectKey | string | Nein | Projektschlüssel |
| ProjectName | string | Nein | Projektname |
| IsActive | bool | Nein | Aktiv |

#### 1.21 Ticket (UserSection)

**Semantik**: Ticket/Issue von einem externen System.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| TicketProject | TicketProject | Nein | Projekt |
| Key | string | Nein | Ticket-Schlüssel |
| Summary | string | Nein | Zusammenfassung |
| Description | string | Ja | Beschreibung |
| Status | string | Nein | Status |
| Type | string | Nein | Typ |
| Priority | string | Ja | Priorität |
| Assignee | string | Ja | Zugewiesener Benutzer |
| Reporter | string | Ja | Ersteller |
| CreatedDate | DateTime | Nein | Erstellungsdatum |
| UpdatedDate | DateTime | Nein | Änderungsdatum |
| DueDate | DateTime? | Ja | Fälligkeitsdatum |
| EstimatedHours | double | Nein | Geschätzte Stunden |
| LoggedHours | double | Nein | Erfasste Stunden |

#### 1.22 CalendarItem (Projectplanning)

**Semantik**: Kalendereintrag für Projektplanung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Calendar | Calendar | Nein | Kalender |
| Title | string | Nein | Titel |
| Description | string | Ja | Beschreibung |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| IsAllDay | bool | Nein | Ganztägig |
| IsRecurring | bool | Nein | Wiederkehrend |
| RecurrencePattern | string | Ja | Wiederholungsmuster |
| Color | Color | Nein | Farbe |
| ResourceId | TypedObjectId<IResource> | Ja | Ressource |

#### 1.23 Dependency (Projectplanning)

**Semantik**: Abhängigkeit zwischen Planungselementen.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| PredecessorId | int | Nein | Vorgänger-ID |
| SuccessorId | int | Nein | Nachfolger-ID |
| Type | DependencyType | Nein | Abhängigkeitstyp |
| LagTime | int | Nein | Verzögerungszeit |

#### 1.24 ProjectplanTask (Projectplanning)

**Semantik**: Aufgabe in einem Projektplan.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Projectplan | Projectplan | Nein | Projektplan |
| Name | string | Nein | Aufgabenname |
| Description | string | Ja | Beschreibung |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| Duration | double | Nein | Dauer in Stunden |
| Progress | int | Nein | Fortschritt in Prozent |
| ParentTaskId | int? | Ja | Übergeordnete Aufgabe |
| ResourceIds | IList<TypedObjectId<IResource>> | Nein | Zugewiesene Ressourcen |
| Dependencies | IList<Dependency> | Nein | Abhängigkeiten |
| IsMilestone | bool | Nein | Meilenstein |
| IsCriticalPath | bool | Nein | Kritischer Pfad |

#### 1.25 LogEntry (Logging)

**Semantik**: Protokolleintrag für Systemereignisse.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| Timestamp | DateTime | Nein | Zeitstempel |
| Level | LogLevel | Nein | Log-Level |
| Message | string | Nein | Nachricht |
| Source | string | Ja | Quelle |
| Category | string | Ja | Kategorie |
| UserId | int? | Ja | Benutzer-ID |
| ObjectType | LogObjectType | Ja | Objekttyp |
| ObjectId | string | Ja | Objekt-ID |
| Details | string | Ja | Details |
| Exception | string | Ja | Ausnahme |

#### 1.26 SystemRequest

**Semantik**: Systemanfrage für asynchrone Verarbeitung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Primärschlüssel |
| RequestType | string | Nein | Anfrage-Typ |
| State | SystemRequestState | Nein | Status |
| CreatedDate | DateTime | Nein | Erstellungsdatum |
| ProcessedDate | DateTime? | Ja | Verarbeitungsdatum |
| Parameters | string | Ja | Parameter (JSON) |
| Result | string | Ja | Ergebnis |
| ErrorMessage | string | Ja | Fehlermeldung |
| UserId | int | Nein | Benutzer-ID |
| Priority | int | Nein | Priorität |

### Klassendiagramm Barbuda.Core

```mermaid
classDiagram
    class Entity {
        <<abstract>>
        +Guid BusinessId
    }
    
    class User {
        +string Login
        +string Email
        +string Forename
        +string Lastname
        +bool IsActive
    }
    
    class Role {
        +string Name
        +Roles RoleEnum
    }
    
    class Permission {
        +string Name
        +string Description
    }
    
    class UserToRoleAssociation {
    }
    
    class Calendar {
        +string Name
        +Color Color
        +bool IsDefault
    }
    
    class PlanningItem {
        +string Name
        +DateTime StartDate
        +DateTime EndDate
        +double Effort
        +Status Status
    }
    
    class Projectplan {
        +string Name
        +Status Status
        +double Version
    }
    
    class Invoice {
        +string InvoiceNumber
        +DateTime InvoiceDate
        +decimal InvoiceTotal
    }
    
    class InvoicePosition {
        +int PositionNumber
        +string Description
        +decimal Quantity
        +decimal TotalPrice
    }
    
    class Document {
        +string FileName
        +long FileSize
        +DocumentType Type
    }
    
    class WorkingTimeAccountEntry {
        +TimeSpan Duration
        +decimal ProjectQuotaActual
        +bool IsApproved
    }
    
    class Message {
        +string Subject
        +MessageType Type
        +bool IsRead
    }
    
    Entity <|-- User
    Entity <|-- Calendar
    Entity <|-- PlanningItem
    Entity <|-- Projectplan
    Entity <|-- Invoice
    Entity <|-- Document
    Entity <|-- WorkingTimeAccountEntry
    
    User "1" --> "*" UserToRoleAssociation : has
    Role "1" --> "*" UserToRoleAssociation : has
    Role "1" --> "*" Permission : contains
    
    PlanningItem "*" --> "0..1" User : CreatorId
    PlanningItem "*" --> "0..1" User : ResourceId
    
    Projectplan "*" --> "0..1" User : CreatorId
    
    Invoice "*" --> "0..1" User : CreatorId
    Invoice "1" --> "*" InvoicePosition : contains
    Invoice "0..1" --> "0..1" Invoice : Predecessor
    
    WorkingTimeAccountEntry "*" --> "0..1" User : ResourceId
    
    Message "*" --> "0..1" User : RecipientId
```

## 2. Barbuda.Connector.Core.Resource

### Übersicht
Verwaltet interne Ressourcen (Mitarbeiter), Teams und Abteilungen.

### Domain-Klassen

#### 2.1 Resource

**Semantik**: Repräsentiert eine Ressource/Mitarbeiter im System.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| Forename | string | Ja | Vorname |
| Surename | string | Ja | Nachname |
| CompleteName | string | Nein | Vollständiger Name |
| UserName | string | Ja | Benutzername |
| WeekCapacity | double | Nein | Wochenkapazität |
| WeeklyHoursOfWork | decimal | Nein | Wochenarbeitszeit |
| IsActive | bool | Nein | Aktiv |
| IsDeleted | bool | Nein | Gelöscht |
| Team | ITeam | Ja | Team |
| Department | IDepartment | Ja | Abteilung |
| ResourceType | IResourceType | Ja | Ressourcentyp |
| ExternalCosts | decimal | Nein | Externe Kosten |
| InternalCosts | decimal | Nein | Interne Kosten |
| ProjectQuota | decimal | Nein | Projektquote |
| WorkingTimeAccountingLimitId | int | Nein | Arbeitszeitkonto-Limit |
| CalendarBid | Guid | Nein | Kalender-ID |
| ExternalId | string | Ja | Externe ID |

#### 2.2 Team

**Semantik**: Repräsentiert ein Team in der Organisation.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| TeamId | TypedObjectId<ITeam> | Nein | Team-ID |
| Name | string | Nein | Teamname |
| ShortName | string | Ja | Kürzel |
| Color | Color | Nein | Teamfarbe |
| TextColor | Color | Nein | Textfarbe |
| SortingNumber | short | Nein | Sortierindex |
| Unit | IUnit | Ja | Organisationseinheit |

#### 2.3 Department

**Semantik**: Repräsentiert eine Abteilung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| DepartmentId | TypedObjectId<IDepartment> | Nein | Abteilungs-ID |
| Name | string | Nein | Abteilungsname |
| ShortName | string | Ja | Kürzel |
| Color | Color | Nein | Abteilungsfarbe |
| TextColor | Color | Nein | Textfarbe |

#### 2.4 Unit

**Semantik**: Organisationseinheit.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| UnitId | TypedObjectId<IUnit> | Nein | Einheits-ID |
| Name | string | Nein | Einheitsname |

#### 2.5 ResourceType

**Semantik**: Kategorisiert Ressourcen nach Typ.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceTypeId | TypedObjectId<IResourceType> | Nein | Typ-ID |
| Name | string | Nein | Typname |
| ShortName | string | Ja | Kürzel |
| WorkingTimeAccountingState | WorkingTimeAccountingState | Nein | Arbeitszeiterfassung |

#### 2.6 GenericTeamResource

**Semantik**: Generische Team-basierte Ressource.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| CompleteName | string | Nein | Name |
| Forename | string | Nein | Vorname (leer) |
| Surename | string | Nein | Nachname (leer) |
| WeekCapacity | double | Nein | Kapazität |
| Team | ITeam | Ja | Team |
| IsActive | bool | Nein | Immer false |
| InternalCosts | decimal | Nein | Kosten pro Stunde |

### Klassendiagramm Core.Resource

```mermaid
classDiagram
    class Resource {
        +string Forename
        +string Surename
        +string UserName
        +double WeekCapacity
        +bool IsActive
        +decimal ProjectQuota
    }
    
    class Team {
        +string Name
        +string ShortName
        +Color Color
        +short SortingNumber
    }
    
    class Department {
        +string Name
        +string ShortName
        +Color Color
    }
    
    class Unit {
        +string Name
    }
    
    class ResourceType {
        +string Name
        +string ShortName
    }
    
    class GenericTeamResource {
        +string CompleteName
        +double WeekCapacity
        +decimal InternalCosts
    }
    
    Resource "*" --> "0..1" Team : belongs to
    Resource "*" --> "0..1" Department : belongs to
    Resource "*" --> "0..1" ResourceType : has type
    
    Team "*" --> "0..1" Unit : belongs to
    
    GenericTeamResource "*" --> "0..1" Team : represents
```

## 3. Barbuda.Connector.Core.Absence

### Übersicht
Verwaltet interne Abwesenheiten von Ressourcen.

### Domain-Klassen

#### 3.1 Absence

**Semantik**: Repräsentiert eine Abwesenheit einer Ressource.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AbsenceId | TypedObjectId<IAbsence> | Nein | Abwesenheits-ID |
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| AbsenceReason | string | Ja | Abwesenheitsgrund |
| AbsenceType | AbsenceType | Nein | Abwesenheitstyp |
| StartsWithHalfDay | bool | Nein | Beginnt mit halbem Tag |
| EndsWithHalfDay | bool | Nein | Endet mit halbem Tag |
| Duration | TimeSpan | Nein | Dauer (berechnet) |

#### 3.2 AbsenceReason (Enumeration)

**Semantik**: Kategorisiert Abwesenheitsgründe.

| Wert | Bedeutung |
|------|-----------|
| Illness (1) | Krankheit |
| ProfessionalTraining (2) | Fortbildung |
| Learning (3) | Schulung |
| Absent (4) | Abwesend |
| VacationApproved (5) | Urlaub genehmigt |
| VacationRequested (6) | Urlaub beantragt |

### Klassendiagramm Core.Absence

```mermaid
classDiagram
    class Absence {
        +DateTime StartDate
        +DateTime EndDate
        +string AbsenceReason
        +bool StartsWithHalfDay
        +bool EndsWithHalfDay
        +TimeSpan Duration
    }
    
    class AbsenceReason {
        <<enumeration>>
        Illness
        ProfessionalTraining
        Learning
        Absent
        VacationApproved
        VacationRequested
    }
    
    Absence --> AbsenceReason : has reason
```

## 4. Barbuda.Connector.Core.TeamResource

### Übersicht
Legacy-Modul für Team-basierte Ressourcenverwaltung.

### Domain-Klassen

#### 4.1 TeamResource

**Semantik**: Repräsentiert ein Team als Ressource (Legacy).

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| CompleteName | string | Nein | Teamname |
| WeekCapacity | double | Nein | Wochenkapazität (min 36h) |
| AssociatedResources | IList<IResource> | Nein | Teammitglieder |
| TeamColor | Color | Nein | Teamfarbe |
| TextColor | Color | Nein | Textfarbe |
| IsActive | bool | Nein | Immer true |
| Department | IDepartment | Ja | Abteilung |
| ResourceType | IResourceType | Ja | Ressourcentyp |

#### 4.2 AssociatedResource

**Semantik**: Mit TeamResource verknüpfte Ressource.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| Forename | string | Ja | Vorname |
| Surename | string | Ja | Nachname |
| CompleteName | string | Nein | Vollständiger Name |
| WeekCapacity | double | Nein | Wochenkapazität |
| UserName | string | Ja | Benutzername |
| Team | ITeam | Ja | Team |
| ResourceType | IResourceType | Ja | Ressourcentyp |
| IsActive | bool | Nein | Aktiv-Status |
| ProjectQuota | decimal | Nein | Projektquote |

### Klassendiagramm Core.TeamResource

```mermaid
classDiagram
    class TeamResource {
        +string CompleteName
        +double WeekCapacity
        +Color TeamColor
        +bool IsActive
    }
    
    class AssociatedResource {
        +string Forename
        +string Surename
        +double WeekCapacity
        +decimal ProjectQuota
    }
    
    TeamResource "1" --> "*" AssociatedResource : contains
```

## 5. Barbuda.Connector.Core.ProjectOnly

### Übersicht
Vereinfachte Projektverwaltung ohne Task-Hierarchie.

### Domain-Klassen

#### 5.1 Project

**Semantik**: Repräsentiert ein Projekt für Zeiterfassung und Abrechnung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ProjectId | TypedObjectId<IProject> | Nein | Projekt-ID |
| Name | string | Nein | Projektname |
| ProjectNumber | string | Ja | Projektnummer |
| Description | string | Ja | Beschreibung |
| StartDate | DateTime? | Ja | Startdatum |
| FinishDate | DateTime? | Ja | Enddatum |
| IsActive | bool | Nein | Aktiv |
| IsDeleted | bool | Nein | Gelöscht |
| IsTimeRegistrationAllowed | bool | Nein | Zeiterfassung erlaubt |
| IsProductive | bool | Nein | Produktiv |
| Priority | int | Nein | Priorität |
| Probability | int | Nein | Wahrscheinlichkeit |
| BusinessPartnerId | TypedObjectId<IBusinessPartner> | Ja | Geschäftspartner |
| ProjectManagerId | TypedObjectId<IResource> | Ja | Projektleiter |
| ProjectContactId | TypedObjectId<IContact> | Ja | Kontaktperson |
| ProjectType | IProjectType | Ja | Projekttyp |
| BudgetGroupId | TypedObjectId<IBudgetGroup> | Ja | Budgetgruppe |
| CostUnit | string | Ja | Kostenträger |
| ProjectGroup | string | Ja | Projektgruppe |
| ProjectManagementEffort | decimal | Nein | PM-Aufwand |
| Folder | string | Ja | Ordner |
| CustomerName | string | Ja | Kundenname |

#### 5.2 ProjectTask

**Semantik**: Arbeitspaket/Aufgabe in einem Projekt.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ProjectTaskId | TypedObjectId<IProjectTask> | Nein | Aufgaben-ID |
| TaskName | string | Nein | Aufgabenname |
| Description | string | Ja | Beschreibung |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| EstimatedTime | double | Nein | Geschätzte Zeit |
| PlannedHours | double | Nein | Geplante Stunden |
| PerformedEffort | double | Nein | Erbrachter Aufwand |
| RemainingHours | double | Nein | Verbleibende Stunden |
| Status | StatusProjectTask | Nein | Status |
| TimeTrackingStatus | TimeTrackingStatus | Nein | Zeiterfassungsstatus |
| PricePerUnit | decimal | Nein | Preis pro Einheit |
| QuantityEffortOffered | decimal | Nein | Angebotene Menge |
| QuantityEffortEstimated | decimal | Nein | Geschätzte Menge |
| ExternalCostsOffered | decimal | Nein | Externe Kosten |
| OfferedPriceType | OfferPriceType | Nein | Preistyp |
| Project | IProject | Nein | Projekt |
| ProjectTaskType | IProjectTaskType | Ja | Aufgabentyp |
| ParentTask | IProjectTask | Ja | Übergeordnete Aufgabe |
| Tasks | IList<IProjectTask> | Nein | Unteraufgaben |
| ExplicitTimeTrackingResourceIds | IList<TypedObjectId<IResource>> | Nein | Erlaubte Ressourcen |
| CreatedBy | string | Ja | Erstellt von |
| CreatedAt | DateTime? | Ja | Erstellungsdatum |
| ChangedBy | string | Ja | Geändert von |
| ChangedAt | DateTime? | Ja | Änderungsdatum |

#### 5.3 RecordedTime

**Semantik**: Erfasste Arbeitszeit auf Projektaufgaben.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| RecordedTimeId | ObjectId | Nein | Zeit-ID |
| RecordDate | DateTime | Nein | Erfassungsdatum |
| Hours | double | Nein | Stunden |
| Activity | string | Ja | Tätigkeit |
| CreateDate | DateTime | Nein | Erstellungsdatum |
| UpdateDate | DateTime | Nein | Aktualisierungsdatum |
| EndTime | DateTime | Nein | Endzeit (berechnet) |
| Project | IProject | Nein | Projekt |
| ProjectTask | IProjectTask | Ja | Projektaufgabe |
| ResourceId | TypedObjectId<IResource> | Nein | Ressource |
| ModuleField | string | Ja | Modulfeld |

#### 5.4 ProjectType

**Semantik**: Kategorisiert Projekte nach Typ.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ProjectTypeId | TypedObjectId<IProjectType> | Nein | Typ-ID |
| Name | string | Nein | Typname |
| IsActive | bool | Nein | Aktiv |
| IsRelevantForProjectQuota | bool | Nein | Relevant für Projektquote |

#### 5.5 ProjectTaskType

**Semantik**: Kategorisiert Projektaufgaben nach Typ.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ProjectTaskTypeId | TypedObjectId<IProjectTaskType> | Nein | Typ-ID |
| Name | string | Nein | Typname |
| IsActive | bool | Nein | Aktiv |
| PricePerHour | decimal | Nein | Stundensatz |

#### 5.6 BudgetGroup

**Semantik**: Gruppiert Projekte nach Budget.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BudgetGroupId | TypedObjectId<IBudgetGroup> | Nein | Gruppen-ID |
| Name | string | Nein | Gruppenname |
| IsActive | bool | Nein | Aktiv |

### Klassendiagramm Core.ProjectOnly

```mermaid
classDiagram
    class Project {
        +string Name
        +string ProjectNumber
        +DateTime StartDate
        +DateTime FinishDate
        +bool IsActive
        +int Priority
    }
    
    class ProjectTask {
        +string TaskName
        +DateTime StartDate
        +DateTime EndDate
        +double EstimatedTime
        +double PerformedEffort
        +StatusProjectTask Status
    }
    
    class RecordedTime {
        +DateTime RecordDate
        +double Hours
        +string Activity
    }
    
    class ProjectType {
        +string Name
        +bool IsActive
    }
    
    class ProjectTaskType {
        +string Name
        +decimal PricePerHour
    }
    
    class BudgetGroup {
        +string Name
        +bool IsActive
    }
    
    Project "*" --> "0..1" ProjectType : has type
    Project "*" --> "0..1" BudgetGroup : belongs to
    
    ProjectTask "*" --> "1" Project : belongs to
    ProjectTask "*" --> "0..1" ProjectTaskType : has type
    ProjectTask "*" --> "0..1" ProjectTask : parent
    ProjectTask "1" --> "*" ProjectTask : children
    
    RecordedTime "*" --> "1" Project : on project
    RecordedTime "*" --> "0..1" ProjectTask : on task
```

## 6. Barbuda.Connector.Sage.Absence

### Übersicht
Integration mit Sage ERP für Abwesenheitsdaten.

### Domain-Klassen

#### 6.1 Absence

**Semantik**: Sage HR System Abwesenheitsdaten.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AbsenceId | TypedObjectId<IAbsence> | Nein | Abwesenheits-ID |
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| AbsenceReason | string | Ja | Abwesenheitsgrund (Sage) |
| AbsenceType | AbsenceType | Nein | Immer Absence |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| StartsWithHalfDay | bool | Nein | Halbtag-Start |
| EndsWithHalfDay | bool | Nein | Halbtag-Ende |
| Duration | TimeSpan | Nein | Dauer |
| EmployeeId | string | Nein | Sage Mitarbeiter-ID |
| MandantId | int | Nein | Sage Mandant |
| InternalPrimaryKey | AbsenceId | Nein | Zusammengesetzter Schlüssel |

#### 6.2 AbsenceId

**Semantik**: Zusammengesetzter Schlüssel für Sage-Abwesenheiten.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| EmployeeId | string | Nein | Mitarbeiter-ID |
| StartDate | DateTime | Nein | Startdatum |
| Mandant | int | Nein | Mandant (Standard: 1) |

### Klassendiagramm Sage.Absence

```mermaid
classDiagram
    class Absence {
        +string AbsenceReason
        +DateTime StartDate
        +DateTime EndDate
        +TimeSpan Duration
        +string EmployeeId
        +int MandantId
    }
    
    class AbsenceId {
        +string EmployeeId
        +DateTime StartDate
        +int Mandant
    }
    
    Absence "1" --> "1" AbsenceId : has key
```

## 7. Barbuda.Connector.Sage.BusinessPartner

### Übersicht
Integration mit Sage ERP für Geschäftspartner, Kunden und Lieferanten.

### Domain-Klassen

#### 7.1 BusinessPartner

**Semantik**: Geschäftspartner aus Sage ERP.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CustomerId | TypedObjectId<IBusinessPartner> | Nein | Kunden-ID |
| Name | string | Nein | Firmenname |
| Name2 | string | Ja | Zusatzname |
| Salutation | string | Ja | Anrede |
| PostalAddress | IPostalAddress | Ja | Postanschrift |
| DeliveryAddress | IPostalAddress | Ja | Lieferadresse |
| InvoiceAddress | IPostalAddress | Ja | Rechnungsadresse |
| Email | string | Ja | E-Mail |
| Telephone | string | Ja | Telefon |
| Mobilephone | string | Ja | Mobiltelefon |
| Fax | string | Ja | Fax |
| Website | string | Ja | Webseite |
| IsActive | bool | Nein | Aktiv |
| PrimaryContact | TypedObjectId<IContact> | Ja | Hauptkontakt |
| Folder | string | Ja | Dokumentordner |
| Matchcode | string | Ja | Suchcode |
| CustomerNumber | string | Ja | Kundennummer |
| PmEffort | double? | Ja | PM-Aufwand |

#### 7.2 ContactPerson

**Semantik**: Kontaktperson bei Geschäftspartner.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ContactId | TypedObjectId<IContact> | Nein | Kontakt-ID |
| FirstName | string | Ja | Vorname |
| LastName | string | Ja | Nachname |
| FullName | string | Nein | Vollständiger Name |
| Title | string | Ja | Titel |
| Salutation | string | Ja | Anrede |
| LetterSalutation | string | Ja | Briefanrede |
| Division | string | Ja | Abteilung |
| Position | string | Ja | Position |
| Group | string | Ja | Gruppe |
| Mail | string | Ja | E-Mail |
| Phone | string | Ja | Telefon |
| Mobile | string | Ja | Mobil |
| PhonePrivate | string | Ja | Privat-Telefon |
| PhoneVehicle | string | Ja | Fahrzeug-Telefon |
| Fax | string | Ja | Fax |
| BusinessPartner | IBusinessPartner | Nein | Geschäftspartner |
| AddressId | ObjectId | Nein | Adress-ID |

#### 7.3 Customer

**Semantik**: Kundensicht auf Geschäftspartner.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CustomerId | TypedObjectId<ICustomer> | Nein | Kunden-ID |
| BusinessPartner | IBusinessPartner | Nein | Geschäftspartner |
| IsActive | bool | Nein | Aktiv |

#### 7.4 Supplier

**Semantik**: Lieferantensicht auf Geschäftspartner.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| SupplierId | TypedObjectId<ISupplier> | Nein | Lieferanten-ID |
| BusinessPartner | IBusinessPartner | Nein | Geschäftspartner |
| IsActive | bool | Nein | Aktiv |

#### 7.5 GeneralLedgerAccount

**Semantik**: Hauptbuchkonto aus Sage.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AccountId | TypedObjectId<IBaseAccount> | Nein | Konto-ID |
| AccountNumber | string | Nein | Kontonummer |
| Name | string | Nein | Kontoname |
| AccountType | string | Ja | Kontotyp |
| IsActive | bool | Nein | Aktiv |
| TaxCode | ITaxCode | Ja | Steuerschlüssel |

#### 7.6 CostUnit

**Semantik**: Kostenträger aus Sage.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CostUnitId | ObjectId | Nein | Kostenträger-ID |
| CostUnitIdStr | string | Nein | Kostenträger-String |
| Name | string | Nein | Name |
| IsActive | bool | Nein | Aktiv |
| AdressName | string | Ja | Kundenname |

#### 7.7 CostCenter

**Semantik**: Kostenstelle aus Sage.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CostCenterId | ObjectId | Nein | Kostenstellen-ID |
| Name | string | Nein | Name |
| GroupId | string | Ja | Gruppen-ID |
| CostCenters | IList<ICostCenter> | Nein | Unter-Kostenstellen |

### Klassendiagramm Sage.BusinessPartner

```mermaid
classDiagram
    class BusinessPartner {
        +string Name
        +string CustomerNumber
        +string Email
        +bool IsActive
    }
    
    class ContactPerson {
        +string FirstName
        +string LastName
        +string Mail
        +string Phone
    }
    
    class Customer {
        +bool IsActive
    }
    
    class Supplier {
        +bool IsActive
    }
    
    class GeneralLedgerAccount {
        +string AccountNumber
        +string Name
    }
    
    class CostUnit {
        +string Name
        +bool IsActive
    }
    
    class CostCenter {
        +string Name
        +string GroupId
    }
    
    BusinessPartner "1" --> "*" ContactPerson : has contacts
    Customer "1" --> "1" BusinessPartner : references
    Supplier "1" --> "1" BusinessPartner : references
    CostCenter "1" --> "*" CostCenter : sub-centers
```

## 8. Barbuda.Connector.Sage.ProjectInvoicing

### Übersicht
Sage ERP Projektabrechnung und Rechnungsstellung.

### Domain-Klassen

#### 8.1 SanBsMessage

**Semantik**: Sage Rechnungsnachricht-Header.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Nachrichten-ID |
| ClientId | int | Nein | Mandant (immer 1) |
| MessageSource | string | Nein | Quellsystem ("barbuda") |
| IsChanged | bool | Nein | Änderungsflag |
| IsStorno | bool | Nein | Storno (immer false) |
| ProcessingStatus | ProjectInvoicingStatus | Nein | Verarbeitungsstatus |
| MessageDate | DateTime? | Ja | Nachrichtendatum |
| ProcessingDate | DateTime? | Ja | Verarbeitungsdatum |
| ProcessingUser | string | Ja | Verarbeitender Benutzer |
| ProcessingText | string | Ja | Verarbeitungstext |

#### 8.2 SanBsDocument

**Semantik**: Sage Rechnungsdokument-Header.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| MessageId | int | Nein | Nachrichten-ID |
| ClientId | int | Nein | Mandant (immer 1) |
| DocumentType | string | Nein | Dokumenttyp |
| Account | string | Ja | Kundenkonto |
| DocumentDate | DateTime | Nein | Dokumentdatum |
| MatchCode | string | Ja | Kunden-Matchcode |
| ReferenceNumber | string | Ja | Referenznummer |
| ReferenzSign | string | Ja | Referenzzeichen |
| Memo | string | Ja | Notiz |
| CostUnit | string | Ja | Kostenträger |
| ContactId | int | Ja | Kontaktperson-ID |
| BarbudaProjectId | int | Ja | Barbuda Projekt-ID |
| DocumentId | int? | Ja | Generierte Dokument-ID |
| ReferenceDocumentId | int? | Ja | Referenzdokument-ID |
| IsDeliveryConfirmation | bool | Nein | Immer false |

#### 8.3 SanBsDocumentPosition

**Semantik**: Sage Rechnungsposition.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| MessageId | int | Nein | Nachrichten-ID |
| MessagePositionId | int | Nein | Positions-ID |
| ClientId | int | Nein | Mandant (immer 1) |
| ItemNumber | string | Ja | Artikelnummer |
| Description1 | string | Ja | Beschreibung 1 |
| Description2 | string | Ja | Beschreibung 2 |
| PositionText | string | Ja | Positionstext |
| DimensionText | string | Ja | Dimensionstext |
| Quantity | decimal | Nein | Menge |
| UnitPrice | decimal | Nein | Einzelpreis |
| Discount | decimal? | Ja | Rabatt |
| DeliveryDate | DateTime | Nein | Lieferdatum |
| PositionType | PositionType | Nein | Positionstyp |
| BarbudaProjectTaskId | int | Ja | Barbuda Aufgaben-ID |
| DocumentPositionId | int? | Ja | Generierte Positions-ID |
| ReferenceDocumentPositionId | int? | Ja | Referenzpositions-ID |

#### 8.4 ArticleMapping

**Semantik**: Zuordnung Barbuda-Preistypen zu Sage-Artikeln.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| OfferPriceType | OfferPriceType | Nein | Preistyp |
| BarbudaArticleNumber | string | Nein | Barbuda-Artikelnummer |
| SageArticleNumber | string | Nein | Sage-Artikelnummer |

### Klassendiagramm Sage.ProjectInvoicing

```mermaid
classDiagram
    class SanBsMessage {
        +int Id
        +string MessageSource
        +ProjectInvoicingStatus ProcessingStatus
        +DateTime MessageDate
    }
    
    class SanBsDocument {
        +int MessageId
        +string DocumentType
        +DateTime DocumentDate
        +string Account
        +int BarbudaProjectId
    }
    
    class SanBsDocumentPosition {
        +int MessageId
        +int MessagePositionId
        +string ItemNumber
        +decimal Quantity
        +decimal UnitPrice
    }
    
    class ArticleMapping {
        +OfferPriceType OfferPriceType
        +string BarbudaArticleNumber
        +string SageArticleNumber
    }
    
    SanBsMessage "1" --> "1" SanBsDocument : has document
    SanBsDocument "1" --> "*" SanBsDocumentPosition : has positions
```

## 9. Barbuda.Connector.Jira.Issue

### Übersicht
Integration mit Atlassian JIRA für Issue-Tracking.

### Domain-Klassen

#### 9.1 JiraProject

**Semantik**: JIRA-Projekt.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| IssueProjectId | ObjectId | Nein | Projekt-ID |
| Key | string | Nein | Projektschlüssel |
| Name | string | Nein | Projektname |

#### 9.2 JiraIssue

**Semantik**: JIRA-Issue für Zeiterfassung.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| IssueId | ObjectId | Nein | Issue-ID |
| Key | string | Nein | Issue-Schlüssel |
| Summary | string | Nein | Zusammenfassung |
| Description | string | Ja | Beschreibung |
| Type | string | Nein | Issue-Typ |
| Status | string | Nein | Status |
| Assignee | string | Ja | Zugewiesener Benutzer |
| Url | string | Ja | JIRA-URL |
| TimeEstimatedInHours | double | Nein | Geschätzte Zeit |
| TimeSpentInHours | double | Nein | Verbrachte Zeit |

#### 9.3 JiraSprint

**Semantik**: JIRA-Sprint.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| SprintId | ObjectId | Nein | Sprint-ID |
| Name | string | Nein | Sprint-Name |
| State | string | Nein | Sprint-Status |
| BoardId | int | Nein | Board-ID |

#### 9.4 JiraUserCredentials

**Semantik**: JIRA-Anmeldedaten für Benutzer.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| User | User | Nein | Barbuda-Benutzer |
| JiraUserName | string | Nein | JIRA-Benutzername |
| JiraPasswordEncrypted | string | Nein | Verschlüsseltes Passwort |
| JiraPasswordDecrypted | string | Nein | Entschlüsseltes Passwort |

### Klassendiagramm Jira.Issue

```mermaid
classDiagram
    class JiraProject {
        +string Key
        +string Name
    }
    
    class JiraIssue {
        +string Key
        +string Summary
        +string Status
        +double TimeEstimatedInHours
        +double TimeSpentInHours
    }
    
    class JiraSprint {
        +string Name
        +string State
        +int BoardId
    }
    
    class JiraUserCredentials {
        +string JiraUserName
        +string JiraPasswordEncrypted
    }
    
    class User {
        +string Login
    }
    
    JiraUserCredentials "1" --> "1" User : for user
```

## 10. Barbuda.Connector.SAP.Absence

### Übersicht
Integration mit SAP HR für Abwesenheitsdaten.

### Domain-Klassen

#### 10.1 Absence

**Semantik**: SAP HR Abwesenheitsdaten.

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AbsenceId | TypedObjectId<IAbsence> | Nein | Abwesenheits-ID |
| ResourceId | TypedObjectId<IResource> | Nein | Ressourcen-ID |
| StartDate | DateTime | Nein | Startdatum |
| EndDate | DateTime | Nein | Enddatum |
| AbsenceReason | string | Ja | Abwesenheitsgrund |
| AbsenceType | AbsenceType | Nein | Immer Absence |
| StartsWithHalfDay | bool | Nein | Immer false |
| EndsWithHalfDay | bool | Nein | Immer false |
| Duration | TimeSpan | Nein | Dauer (berechnet) |

### Klassendiagramm SAP.Absence

```mermaid
classDiagram
    class Absence {
        +DateTime StartDate
        +DateTime EndDate
        +string AbsenceReason
        +TimeSpan Duration
    }
```

## Zusammenfassung

Die Domain-Modelle von Barbuda zeigen eine klare Trennung zwischen:

1. **Core-Domain**: Zentrale Geschäftsobjekte und Interfaces
2. **Core-Connectors**: Interne Datenverwaltung (Ressourcen, Abwesenheiten, Projekte)
3. **Sage-Connectors**: ERP-Integration für Geschäftspartner und Abrechnung
4. **Externe Connectors**: JIRA und SAP Integration

Die Architektur nutzt konsequent:
- **TypedObjectId<T>** für typsichere Referenzen
- **Interface-basierte Abstraktion** für Austauschbarkeit
- **Connector-Pattern** für Multi-System-Integration
- **Domain-Driven Design** mit klaren Bounded Contexts

Diese Struktur ermöglicht flexible System-Integration bei gleichzeitiger Wahrung der Datenintegrität und Geschäftslogik.