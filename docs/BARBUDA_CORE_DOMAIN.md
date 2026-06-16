# Barbuda.Core Domain-Modell Dokumentation

Diese Dokumentation enthält eine vollständige Auflistung aller Domainentitäten (Klassen) und Domaininterfaces aus dem Barbuda.Core Modul.

## Domain-Klassendiagramm

```mermaid
classDiagram
    %% Base Classes
    class Entity
    class SystemInformation
    class SystemRequest
    
    %% Security Module
    class User
    class Role
    class Permission
    class UserToRoleAssociation
    class Roles
    
    %% Billing Module
    class Invoice
    class InvoicePosition
    class InvoiceSubposition
    class FlowersInvoice
    class FlowersInvoiceItem
    class ThirdPartyCostItem
    class InvoiceType
    
    %% Documents Module
    class Document
    class DocumentType
    
    %% Messaging Module
    class Message
    class MessageType
    class PlanningItem
    
    %% Projectplanning Module
    class Calendar
    class CalendarItem
    class Projectplan
    class ProjectplanTask
    class Dependency
    class PlanningItemCategory
    class Status
    
    %% WorkingTimeAccount Module
    class WorkingTimeAccountEntry
    class WorkingTimeAccountConfiguration
    class BaseTimeInterval
    class WorkingTimeInterval
    class BreakTimeInterval
    class WorkingTimeAccountEntryType
    
    %% UserSection Module
    class TicketServer
    class TicketProject
    class Ticket
    class TicketServerUserCredentials
    class TicketServerAuthenticationMethods
    class TicketServerTypes
    
    %% Logging Module
    class LogEntry
    class LogMessage
    class LogInfo
    class LogMessageType
    class LogObjectType
    class SystemRequestState
    
    %% Core Interfaces
    class IEntity
    class IResource
    class IProject
    class IProjectTask
    class IAbsence
    
    %% Organization Interfaces
    class ITeam
    class IDepartment
    class IUnit
    class IResourceType
    class IGenericTeamResource
    class ITeamResource
    
    %% Business Partner Interfaces
    class IBusinessPartner
    class ICustomer
    class ISupplier
    class IContact
    class ICustomerContact
    class ICustomerPreview
    
    %% Financial/Accounting Interfaces
    class ICostUnit
    class ICostCenter
    class ICurrency
    class ITaxCode
    class IBaseAccount
    class IGeneralLedgerAccount
    
    %% Address Interfaces
    class IPostalAddress
    class ILetterAddress
    class IAddress
    
    %% Time Tracking Interfaces
    class IRecordedTime
    class ISimpleRecordedTime
    class IPingTime
    
    %% Working Time Account Interfaces
    class IWorkingTimeAccountEntry
    class IWorkingTimeAccountConfiguration
    class IBaseTimeInterval
    class IWorkingTimeInterval
    class IBreakTimeInterval
    class IWorkingTimeAccountPayoutEntry
    
    %% Issue Management Interfaces
    class IIssue
    class IIssueProject
    class ISprint
    class IIssueConnectorCredentials
    
    %% Document Interfaces
    class IDocument
    class ITicketServer
    
    %% Project-Related Interfaces
    class IProjectType
    class IProjectState
    class IProjectTaskType
    class IBudgetGroup
    
    %% Other Interfaces
    class IAccount
    class ICreditor
    class IProjectTaskTime
    
    %% Additional Enums (not yet defined)
    class CustomerContactStatus
    class ProjectStatus
    class ProjectTaskStatus
    class StatusProjectTask
    class TimeTrackingStatus
    class AbsenceType
    class WorkingTimeAccountingState
    class OfferPriceType
    class PlannedTimeUnit
    class IAddressFormat
    
    %% Beziehungen zwischen Klassen (Domainentitäten)
    
    Entity <|-- SystemInformation : erbt von
    Entity <|-- SystemRequest : erbt von
    Entity <|-- User : erbt von
    Entity <|-- Role : erbt von
    Entity <|-- UserToRoleAssociation : erbt von
    Entity <|-- Invoice : erbt von
    Entity <|-- InvoicePosition : erbt von
    Entity <|-- InvoiceSubposition : erbt von
    Entity <|-- FlowersInvoice : erbt von
    Entity <|-- FlowersInvoiceItem : erbt von
    Entity <|-- ThirdPartyCostItem : erbt von
    Entity <|-- Document : erbt von
    Entity <|-- Message : erbt von
    Entity <|-- Calendar : erbt von
    Entity <|-- CalendarItem : erbt von
    Entity <|-- PlanningItem : erbt von
    Entity <|-- Projectplan : erbt von
    Entity <|-- ProjectplanTask : erbt von
    Entity <|-- Dependency : erbt von
    Entity <|-- WorkingTimeAccountEntry : erbt von
    Entity <|-- WorkingTimeAccountConfiguration : erbt von
    Entity <|-- BaseTimeInterval : erbt von
    Entity <|-- TicketServer : erbt von
    Entity <|-- TicketProject : erbt von
    Entity <|-- Ticket : erbt von
    Entity <|-- TicketServerUserCredentials : erbt von
    Entity <|-- LogMessage : erbt von
    
    BaseTimeInterval <|-- WorkingTimeInterval : erbt von
    BaseTimeInterval <|-- BreakTimeInterval : erbt von
    
    User "1" --> "*" UserToRoleAssociation : hat
    UserToRoleAssociation "*" --> "1" Role : referenziert
    UserToRoleAssociation --> IResource : referenziert ResourceId
    Role "1" --> "*" Permission : hat
    
    Invoice "1" --> "*" InvoicePosition : enthält
    Invoice --> IResource : hat CreatorId
    Invoice --> Invoice : hat Predecessor
    InvoicePosition "*" --> "1" Invoice : gehört zu
    InvoicePosition "1" --> "*" InvoiceSubposition : enthält
    InvoicePosition --> IResource : hat VerifierResourceId
    InvoiceSubposition "*" --> "1" InvoicePosition : gehört zu
    InvoiceSubposition --> IProjectTask : referenziert
    
    FlowersInvoiceItem "*" --> "1" FlowersInvoice : gehört zu
    FlowersInvoiceItem --> ThirdPartyCostItem : hat
    FlowersInvoiceItem --> IProjectTask : referenziert
    ThirdPartyCostItem --> IProjectTask : referenziert
    
    Message --> PlanningItem : bezieht sich auf
    
    CalendarItem "*" --> "1" Calendar : gehört zu
    
    PlanningItem --> IResource : hat CreatorId
    PlanningItem --> IResource : hat ResourceId
    PlanningItem --> IResource : hat RequiresFeedbackResourceId
    PlanningItem --> IProject : referenziert
    PlanningItem --> IProjectTask : referenziert
    
    Projectplan --> IResource : hat CreatorId
    Projectplan --> IProject : referenziert
    
    ProjectplanTask "*" --> "1" Projectplan : gehört zu
    ProjectplanTask --> ProjectplanTask : hat ParentProjectplanTask
    ProjectplanTask "1" --> "*" ProjectplanTask : hat Children
    ProjectplanTask --> IProjectTask : referenziert
    
    Dependency --> ProjectplanTask : hat StartTask
    Dependency --> ProjectplanTask : hat EndTask
    
    WorkingTimeAccountEntry --> IResource : referenziert
    WorkingTimeAccountEntry --> IAbsence : referenziert
    WorkingTimeAccountEntry --> IWorkingTimeAccountEntry : implementiert
    
    TicketProject "*" --> "1" TicketServer : gehört zu
    Ticket "*" --> "1" TicketServer : gehört zu
    
    LogMessage "1" --> "*" LogEntry : enthält
    LogMessage "1" --> "*" LogInfo : enthält
    
    %% Beziehungen zu Enums
    TicketServer --> TicketServerAuthenticationMethods : nutzt
    TicketServer --> TicketServerTypes : nutzt
    Document --> DocumentType : nutzt
    Invoice --> InvoiceType : nutzt
    Message --> MessageType : nutzt
    PlanningItem --> PlanningItemCategory : nutzt
    PlanningItem --> Status : nutzt
    Projectplan --> Status : nutzt
    WorkingTimeAccountEntry --> WorkingTimeAccountEntryType : nutzt
    LogMessage --> LogObjectType : nutzt
    LogMessage --> LogMessageType : nutzt
    SystemRequest --> SystemRequestState : nutzt
    Role --> Roles : nutzt RoleEnum
    
    %% Weitere Beziehungen zu anderen Entities/Interfaces
    Invoice --> ICreditor : hat CreditorId
    InvoicePosition --> IAccount : hat AccountCreditId/DebitId
    InvoiceSubposition --> ICostCenter : hat CostCenterId
    InvoiceSubposition --> ICostUnit : hat CostUnitId
    ProjectplanTask --> ISprint : hat SprintId
    
    %% Beziehungen zwischen Interfaces
    
    IEntity <|-- IAddress : erbt von
    IBaseAccount <|-- IGeneralLedgerAccount : erbt von
    IResource <|-- IGenericTeamResource : erbt von
    IResource <|-- ITeamResource : erbt von
    IBaseTimeInterval <|-- IWorkingTimeInterval : erbt von
    IBaseTimeInterval <|-- IBreakTimeInterval : erbt von
    
    IResource --> ITeam : hat
    IResource --> IDepartment : hat
    IResource --> IResourceType : hat
    
    IProject --> IBusinessPartner : hat BusinessPartnerId
    IProject --> IContact : hat ProjectContactId
    IProject --> IResource : hat ProjectManagerId
    IProject --> IProjectType : hat
    IProject --> IBudgetGroup : hat
    
    IProjectTask --> IProject : gehört zu
    IProjectTask --> IProjectTask : hat ParentTask
    IProjectTask --> IProjectTaskType : hat
    IProjectTask --> IResource : hat ExplicitTimeTrackingResourceIds
    
    IAbsence --> IResource : gehört zu
    
    ITeam --> IUnit : gehört zu
    ITeamResource --> IResource : hat AssociatedResources
    
    ICustomer --> IBusinessPartner : hat
    ISupplier --> IBusinessPartner : hat
    
    IContact --> IBusinessPartner : gehört zu
    ICustomerContact --> IContact : hat ReferencePerson
    
    IBusinessPartner --> IPostalAddress : hat PostalAddress
    IBusinessPartner --> IPostalAddress : hat InvoiceAddress
    IBusinessPartner --> IPostalAddress : hat DeliveryAddress
    IBusinessPartner --> IContact : hat PrimaryContact
    
    IGeneralLedgerAccount --> ITaxCode : hat
    
    IRecordedTime --> IProject : referenziert
    IRecordedTime --> IProjectTask : referenziert
    IRecordedTime --> IResource : hat ResourceId
    
    IWorkingTimeAccountEntry --> IResource : hat ResourceId
    IWorkingTimeAccountEntry --> IAbsence : hat AbsenceId
    
    IBaseTimeInterval --> IResource : hat ResourceId
    
    IIssueConnectorCredentials --> User : hat
    
    IProjectTaskTime --> IProjectTask : referenziert
    IProjectTaskTime --> IResource : referenziert
    
    %% Beziehungen von Interfaces zu Enums
    ICustomerContact --> CustomerContactStatus : nutzt
    IProject --> ProjectStatus : nutzt
    IProjectTask --> OfferPriceType : nutzt
    IProjectTask --> PlannedTimeUnit : nutzt
    IProjectTask --> ProjectTaskStatus : nutzt PlanStatus
    IProjectTask --> StatusProjectTask : nutzt Status
    IProjectTask --> TimeTrackingStatus : nutzt
    IAbsence --> AbsenceType : nutzt
    IResourceType --> WorkingTimeAccountingState : nutzt
    IWorkingTimeAccountEntry --> WorkingTimeAccountEntryType : nutzt EntryType
    ILetterAddress --> IAddressFormat : nutzt
    
    %% Beziehungen zwischen Klassen und Interfaces
    
    WorkingTimeInterval --> IWorkingTimeInterval : implementiert
    BreakTimeInterval --> IBreakTimeInterval : implementiert
    Document --> IDocument : implementiert
    TicketServer --> ITicketServer : implementiert
```

## Inhaltsverzeichnis

- [Domainentitäten (Klassen)](#domainentitäten-klassen)
  - [Base Classes](#base-classes)
  - [Security Module](#security-module)
  - [Billing Module](#billing-module)
  - [Documents Module](#documents-module)
  - [Messaging Module](#messaging-module)
  - [Projectplanning Module](#projectplanning-module)
  - [WorkingTimeAccount Module](#workingtimeaccount-module)
  - [UserSection Module](#usersection-module)
  - [Logging Module](#logging-module)
- [Domaininterfaces](#domaininterfaces)
  - [Core Interfaces](#core-interfaces)
  - [Organization Interfaces](#organization-interfaces)
  - [Business Partner Interfaces](#business-partner-interfaces)
  - [Financial/Accounting Interfaces](#financialaccounting-interfaces)
  - [Address Interfaces](#address-interfaces)
  - [Time Tracking Interfaces](#time-tracking-interfaces)
  - [Working Time Account Interfaces](#working-time-account-interfaces)
  - [Issue Management Interfaces](#issue-management-interfaces)
  - [Document Interfaces](#document-interfaces)
  - [Project-Related Interfaces](#project-related-interfaces)

---

# Domainentitäten (Klassen)

## Base Classes

### Entity (Base Class)

**Package**: Com.QueoFlow.Barbuda.Core.Domain  
**Semantik**: Basisklasse für die Persistierung mit BusinessId

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BusinessId | Guid | Nein | Die BusinessId von diesem Entity |
| ID | int | Nein | Der Primärschlüssel für das Entity in der DB |

### SystemInformation (System Management)

**Package**: Com.QueoFlow.Barbuda.Core.Domain  
**Semantik**: System-Informationen für die Barbuda-Installation

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CreationDate | DateTime | Nein | Das Erstellungsdatum |
| AllowPhone | bool | Nein | Ob der Kunde angerufen werden darf |
| City | string | Ja | Die Stadt |
| Company | string | Ja | Die Firma |
| Division | string | Ja | Die Abteilung |
| Email | string | Ja | Die Email |
| Forename | string | Ja | Der Vorname |
| IsBarbudaFreeUnlocked | bool | Nein | Ob Barbuda für unbegrenzte Zeit freigeschaltet ist |
| Lastname | string | Ja | Der Nachname |
| Phone | string | Ja | Die Telefonnummer |
| Position | string | Ja | Die Position des Mitarbeiters |
| Street | string | Ja | Die Straße |
| UnlockDate | DateTime? | Ja | Das Freischaltdatum |
| Zip | string | Ja | Die Postleitzahl |

### SystemRequest (System Management)

**Package**: Com.QueoFlow.Barbuda.Core.Domain  
**Semantik**: Anforderung eines neuen Systems

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CreationDate | DateTime | Nein | Das Datum der Erstellung |
| Forename | string | Ja | Der Vorname des Nutzers |
| Lastname | string | Ja | Der Nachname des Nutzers |
| Login | string | Ja | Der Loginname |
| PasswordHash | string | Ja | Hash vom initialen Passwort |
| RequestState | SystemRequestState | Nein | Der Status der Systemanforderung |
| Salt | string | Ja | Der Salt für das Passwort |
| Systemname | string | Ja | Der Systemname |

## Security Module

### User (Security)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Security  
**Semantik**: Nutzer in Barbuda

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| City | string | Ja | Die Stadt |
| Company | string | Ja | Der Firmenname |
| ConfirmationDate | DateTime? | Ja | Datum der Registrierungsbestätigung |
| Country | string | Ja | Das Land |
| CurrentRecordedTimeId | ObjectId | Ja | Id des aktuellen Zeiteintrags |
| Division | string | Ja | Die Abteilung |
| Email | string | Ja | Die Emailadresse |
| EmailSended | bool | Nein | Ob die Email verschickt wurde |
| Forename | string | Ja | Der Vorname |
| IsActive | bool | Nein | Ob der Account aktiv ist |
| IsDataPrivacyContractConfirmed | bool | Nein | Datenschutzbestimmungen zugestimmt |
| IsInRegistration | bool | Nein | Ob in Registrierungsphase |
| IsPasswordReset | bool | Nein | User im Passwort Rücksetz Modus |
| IsPromotionalUsageConfirmed | bool | Nein | Werbliche Nutzung zugestimmt |
| IsRegisterProVersion | bool | Nein | Für Proversion registriert |
| LastLogin | DateTime? | Ja | Datum des letzten Logins |
| Lastname | string | Ja | Der Nachname |
| Login | string | Ja | Der Nutzerlogin |
| LoginCount | int | Nein | Anzahl der Logins |
| ModuleField | string | Ja | Das Modulefeld |
| PasswordHash | string | Ja | Hash des Passworts (read-only) |
| PasswordResetCode | Guid | Nein | Bestätigungscode zum Rücksetzen |
| PasswordResetEmailSended | bool | Nein | Bestätigungsmail versandt |
| PasswordResetEmailSentDate | DateTime? | Ja | Datum der Bestätigungsmail |
| Phone | string | Ja | Die Telefonnummer |
| Position | string | Ja | Die Position |
| RegistrationCode | Guid | Nein | Der Registrierungscode |
| RegistrationDate | DateTime? | Ja | Datum der Registrierung |
| Salt | string | Ja | Salt für das Passwort (read-only) |
| ShowHelpHint | bool | Nein | Hilfedialog anzeigen |
| Street | string | Ja | Die Strasse |
| UserToRoleAssociations | IList<UserToRoleAssociation> | Nein | Liste der Rollen-User-Assoziationen |
| Zip | string | Ja | Die Postleitzahl |

### Role (Security)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Security  
**Semantik**: Verfügbare Rollen in Barbuda

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | int | Nein | Die ID der Rolle |
| Name | string | Nein | Name der Rolle |
| Permissions | IList<Permission> | Nein | Liste der Berechtigungen |
| RoleEnum | Roles | Nein | Enum-Wert der Rolle |

### Permission (Security)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Security  
**Semantik**: Berechtigungen im System (Enumeration)

Enum-Werte: Open_Projectplan, Edit_Projectplan_All, Edit_Projectplan_Limited, Edit_PlanningItem_All, Edit_PlanningItem_Limited, Manage_Users, Manage_Projects, Manage_Calendars, Manage_Resources, Manage_Customers, Manage_Teams, Create_Invoices, Edit_Invoices, Verify_Invoices, View_RecordedTimes_ALL, View_RecordedTimes_Limited, View_ActualTimes_All, View_ActualTimes_Limited, View_ActualTimes_Own, View_UnplannedItems_All, View_UnplannedItems_Limited, View_UnplannedItems_Own, Export_RecordedTimes_All, Move_RecordedTimes_ALL, Import_RecordedTimes

### UserToRoleAssociation (Security)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Security  
**Semantik**: Rolle eines Users in einem Team

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ResourceId | TypedObjectId<IResource> | Ja | Die ResourceId |
| Role | Role | Nein | Die Rolle (berechnet aus _role) |

### Roles (Security - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Security  
**Semantik**: Liste der Rollen für WCF-Austausch

Enum-Werte: Reader=10, ProjectWorker=30, ProjectManager=50, TeamLeader=60, TimeImporter=65, ManagingDirector=70, InvoiceAcquisitor=80, InvoiceVerifier=90, Controlling=95, Administrator=100

## Billing Module

### Invoice (Billing)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing  
**Semantik**: Eine Rechnung

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AcquisitionDate | DateTime | Nein | Datum der Akquise |
| CreateDate | DateTime | Nein | Erstellungsdatum (read-only) |
| CreatorId | TypedObjectId<IResource> | Ja | Creator-ID |
| CreditorId | ObjectId | Ja | Creditor-ID |
| CurrencyCode | string | Ja | Währungscode als dreistelliger ISO-Code |
| ExchangeRate | decimal | Nein | Umrechnungskurs |
| ImagePath | string | Ja | Pfad zum Belegbild |
| InvoiceDate | DateTime | Nein | Rechnungsdatum |
| InvoiceNet | decimal | Nein | Nettobetrag der Rechnung |
| InvoiceNumber | string | Ja | Rechnungsnummer |
| InvoicePositions | IList<InvoicePosition> | Nein | Rechnungspositionen |
| InvoiceText | string | Ja | Rechnungstext |
| InvoiceTotal | decimal | Nein | Bruttobetrag der Rechnung |
| InvoiceType | InvoiceType | Nein | Rechnungstyp |
| IsCancellation | bool | Nein | Ist Stornobuchung |
| IsClosed | bool | Nein | Ist abgeschlossen |
| IsDeleted | bool | Nein | Ist gelöscht |
| IsScan | bool | Nein | Ist Scan |
| Predecessor | Invoice | Ja | Verweis auf Vorgänger |
| ReferenceNumber | string | Ja | Belegnummer |

### InvoicePosition (Billing)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing  
**Semantik**: Rechnungsposition

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AccountCreditId | ObjectId | Nein | Konto (Haben) |
| AccountDebitId | ObjectId | Nein | Konto (Soll) |
| AnnotationText | string | Ja | Anmerkungstext |
| BookingText | string | Ja | Buchungstext |
| Invoice | Invoice | Nein | Parent-Invoice |
| InvoiceSubpositions | IList<InvoiceSubposition> | Nein | Subpositionen |
| IsVerified | bool | Nein | Ist geprüft |
| PositionNumber | string | Ja | Positionsnummer |
| Tax | decimal | Nein | Steuersatz |
| TaxCode | int | Nein | Steuercode |
| Total | decimal | Nein | Teilbetrag der Position |
| VerifierResourceId | TypedObjectId<IResource> | Ja | Prüfer-Resource-ID |
| YEnd | int | Nein | Y-End |
| YStart | int | Nein | Y-Start |

### InvoiceSubposition (Billing)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing  
**Semantik**: Rechnungsunterposition

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CostCenterId | ObjectId | Ja | Kostenstelle |
| CostUnitId | ObjectId | Ja | Kostenträger |
| InvoicePosition | InvoicePosition | Nein | Parent-InvoicePosition |
| ProjectTaskId | TypedObjectId<IProjectTask> | Ja | Projektvorgang-ID |
| SubPositionNumber | int | Nein | Unterpositionsnummer |
| SubTotal | decimal | Nein | Teilbetrag der Position |

### FlowersInvoice (Billing/Flowers)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing.Flowers  
**Semantik**: Beleg aus der Rechnungserfassung Flowers

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Amount | float | Nein | Betrag des Belegs |
| BillingPeriod | string | Ja | Abrechnungsperiode des Belegs |
| CostUnit | string | Ja | Kostenträger des Belegs |
| CreditorName | string | Ja | Kreditorname des Belegs |
| CreditorNumber | string | Ja | Kreditorennummer des Belegs |
| CurrencyCode | string | Ja | Währungscode des Belegs |
| Date | DateTime | Nein | Belegdatum |
| Link | string | Ja | Link zum Beleg in Flowers |
| Number | string | Ja | Belegnummer |

### FlowersInvoiceItem (Billing/Flowers)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing.Flowers  
**Semantik**: Belegposition eines Flowers-Belegs

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Amount | float | Nein | Betrag der Belegposition |
| Annotation | string | Ja | Vermerk der Belegposition |
| Invoice | FlowersInvoice | Nein | Beleg zur Belegposition |
| Number | int | Nein | Positionsnummer |
| ProjectTaskId | TypedObjectId<IProjectTask> | Ja | Projektvorgang zur Belegposition |
| Tax | int | Nein | Steuerprozentsatz zur Belegposition |
| ThirdPartyCostItem | ThirdPartyCostItem | Ja | Fremdkostenposition zur Belegposition |

### ThirdPartyCostItem (Billing/Flowers)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing.Flowers  
**Semantik**: Fremdkostenposition

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Amount | float | Nein | Betrag der Fremdkostenposition |
| Name | string | Ja | Name der Fremdkostenposition |
| ProjectTaskId | TypedObjectId<IProjectTask> | Nein | Projektvorgang zur Fremdkostenposition |

### InvoiceType (Billing - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Billing  
**Semantik**: Rechnungstyp

Enum-Werte: Debit=1 (Rechnung), Credit=2 (Gutschrift)

## Documents Module

### Document (Documents)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Documents  
**Semantik**: Informationen über hochgeladene Dateien

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CreateDate | DateTime | Nein | Erstellungsdatum |
| Creator | string | Ja | Ersteller |
| DocumentMetaData | XmlDocument | Ja | Dokument-Metadaten |
| DocumentType | DocumentType | Nein | Dokumenttyp |
| FileName | string | Ja | Dateiname (berechnet) |
| FileSize | long | Nein | Dateigröße |
| RelatedEntityId | string | Ja | ID der verwandten Entity |
| RelatedEntityTypeName | string | Ja | Typname der verwandten Entity |
| SourceFile | string | Ja | Quelldatei/Dateipfad |

### DocumentType (Documents - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Documents  
**Semantik**: Dokumenttypen

Enum-Werte: Normal=1, Linked=2

## Messaging Module

### Message (Messaging)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Messaging  
**Semantik**: Nachricht im System

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Content | string | Ja | Inhalt der Nachricht |
| MessageType | MessageType | Nein | Typ der Nachricht |
| PlanningItem | PlanningItem | Ja | Zugehöriges PlanningItem |
| ReceiverId | ObjectId | Nein | Empfänger-ID |
| SenderId | ObjectId | Nein | Sender-ID |

### MessageType (Messaging - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Messaging  
**Semantik**: Nachrichtentyp

Enum-Werte: Info=0, Question=1

## Projectplanning Module

### Calendar (Projectplanning)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Kalender mit Events

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Color | Color | Nein | Farbe des Kalenders |
| IsDefault | bool | Nein | Ist Standardkalender |
| Name | string | Nein | Name (von DomainEntityWithIdAndName) |

### CalendarItem (Projectplanning)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Eintrag in einem Kalender

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Calendar | Calendar | Nein | Zugehöriger Kalender |
| EndDate | DateTime? | Ja | Enddatum |
| IsImported | bool | Nein | Element importiert |
| StartDate | DateTime | Nein | Startdatum |
| Uid | string | Ja | Eindeutige ID |
| Name | string | Nein | Name (von DomainEntityWithIdAndName) |

### PlanningItem (Projectplanning)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Planungsitem

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Category | PlanningItemCategory | Nein | Kategorie des PlanningItems |
| ChangedDate | DateTime | Nein | Datum der letzten Änderung |
| Comment | string | Ja | Kommentar zu diesem PlanningItem |
| CreationDate | DateTime | Nein | Erstellungsdatum |
| CreatorId | TypedObjectId<IResource> | Ja | ID der erstellenden Ressource |
| DailyEffort | double | Nein | Täglicher Aufwand (berechnet) |
| DeadLine | DateTime? | Ja | Deadline des Planningitems |
| Duration | int | Nein | Anzahl Tage (berechnet) |
| Effort | double | Nein | Aufwand des PlanningItem |
| EndDate | DateTime | Nein | Enddatum |
| IsFinished | bool | Nein | Ist erledigt |
| IssueIds | IList<string> | Nein | Liste der IssueIds |
| Links | IList<string> | Nein | String mit Links |
| Name | string | Ja | Name des PlanningItem |
| ProjectId | TypedObjectId<IProject> | Ja | ProjectId des PlanningItems |
| ProjectplanTaskId | int? | Ja | ID des Projektplanvorgangs |
| ProjectTaskId | TypedObjectId<IProjectTask> | Ja | ProjectTaskId des PlanningItems |
| RequiresFeedbackComment | string | Ja | Kommentar zum Required Feedback |
| RequiresFeedbackResourceId | TypedObjectId<IResource> | Ja | ID der Ressource für Rücksprache |
| ResourceId | TypedObjectId<IResource> | Ja | ID der zugeordneten Ressource |
| StartDate | DateTime | Nein | Startdatum |
| Status | Status | Nein | Status des PlanningItems |
| TemporaryBusinessId | Guid? | Ja | Temporäre BusinessId |

### Projectplan (Projectplanning)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Projektplan

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ChangeDate | DateTime | Nein | Zeitpunkt der letzten Änderung |
| Comment | string | Ja | Kommentartext |
| CreationDate | DateTime | Nein | Zeitpunkt der Erstellung |
| CreatorId | TypedObjectId<IResource> | Ja | Ersteller des Projektplans |
| IsAutomaticTimeUnlockActive | bool | Nein | Automatische Zeitenfreischaltung |
| Name | string | Ja | Name des Projektplans |
| ProjectId | TypedObjectId<IProject> | Ja | Projektzuordnung |
| ProjectName | string | Ja | Projektname |
| ProjectNumber | string | Ja | Projektnummer |
| Status | Status | Nein | Status des Projektplans |

### ProjectplanTask (Projectplanning)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Projektplanvorgang

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Comment | string | Ja | Kommentar zum Projektplanvorgang |
| Duration | double | Nein | Dauer in Tagen |
| Effort | double | Nein | Geplanter Zeitaufwand |
| EndDate | DateTime | Nein | Enddatum |
| Index | int | Nein | Index des Tasks (1-basiert) |
| IsDurationFix | bool | Nein | Ist Dauer fest |
| IsMilestone | bool | Nein | Wertung als Meilenstein |
| IsTransferable | bool | Nein | In Wochenplanung überführbar |
| IsTransfered | bool | Nein | In Wochenplanung übertragen |
| Name | string | Ja | Name des Planungsvorgangs |
| ParentProjectplanTask | ProjectplanTask | Ja | Parent-ProjectplanTask |
| Probability | int | Nein | Wahrscheinlichkeit |
| Projectplan | Projectplan | Ja | Zugehöriger Projektplan |
| ProjectplanTasks | IList<ProjectplanTask> | Nein | Untergeordnete ProjectplanTasks |
| ProjectTaskId | TypedObjectId<IProjectTask> | Ja | ProjectTaskId des Planungsvorgangs |
| RelativeIndexInHierarchy | int | Nein | Relativer Index (0-basiert) |
| SprintId | ObjectId | Ja | Sprint-ID |
| StartDate | DateTime | Nein | Startdatum |

### Dependency (Projectplanning)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Abhängigkeit zwischen zwei Tasks

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| DistanceInDays | int | Nein | Anzahl Tage zwischen Start- und EndTask |
| EndTask | ProjectplanTask | Nein | Nachfolger-Task |
| StartTask | ProjectplanTask | Nein | Vorgänger-Task |

### PlanningItemCategory (Projectplanning - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Kategorie des Planningitems

Enum-Werte: Planned=0, RequiresFeedback=1, Holiday=2, Away=3, Unplanned=4, Overloaded=9, PlannedOvertime=10

### Status (Projectplanning - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Projectplanning  
**Semantik**: Status eines Projektplans

Enum-Werte: Inactive, Active, Approved

## WorkingTimeAccount Module

### WorkingTimeAccountEntry (WorkingTimeAccount)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.WorkingTimeAccount  
**Semantik**: Arbeitszeitkonto-Eintrag

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AbsenceId | TypedObjectId<IAbsence> | Ja | Abwesenheits-ID |
| CalculationRangeEnd | DateTime | Nein | Ende des Berechnungszeitraums |
| CalculationRangeStart | DateTime | Nein | Start des Berechnungszeitraums |
| ChangedAt | DateTime? | Ja | Zeitpunkt der Änderung |
| ChangedBy | string | Ja | Geändert von |
| Comment | string | Ja | Kommentar |
| CreatedAt | DateTime | Nein | Erstellungszeitpunkt |
| CreatedBy | string | Ja | Erstellt von |
| Duration | TimeSpan | Nein | Dauer |
| EntryType | WorkingTimeAccountEntryType | Nein | Eintragsart |
| HasChangedData | bool | Nein | Hat geänderte Daten |
| IsApproved | bool | Nein | Ist genehmigt |
| IsChangedByHead | bool | Nein | Von Vorgesetztem geändert |
| ProjectQuotaActual | decimal | Nein | Tatsächliche Projektquote |
| ProjectQuotaToReach | decimal | Nein | Zu erreichende Projektquote |
| RecordedProductiveProjectTime | TimeSpan | Nein | Erfasste produktive Projektzeit |
| ResourceId | TypedObjectId<IResource> | Nein | Ressource-ID |
| WorkingTimeAccountEntryId | TypedObjectId<IWorkingTimeAccountEntry> | Nein | Entry-ID (berechnet) |
| WorkingTimeToReach | TimeSpan | Nein | Zu erreichende Arbeitszeit |

### WorkingTimeAccountConfiguration (WorkingTimeAccount)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.WorkingTimeAccount  
**Semantik**: Konfiguration des Arbeitszeitkontos

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| LowerLimitFactor | decimal | Nein | Unterer Grenzwert-Faktor |
| LowerWarningFactor | decimal | Nein | Unterer Warnwert-Faktor |
| UpperLimitFactor | decimal | Nein | Oberer Grenzwert-Faktor |
| UpperWarningFactor | decimal | Nein | Oberer Warnwert-Faktor |
| UserCanModifyIntervalsInCalculation | bool | Nein | Nutzer kann Intervalle in Berechnung ändern |
| UserCanModifyIntervalsToDaysInThePast | int | Nein | Tage in Vergangenheit für Änderungen |

### BaseTimeInterval (WorkingTimeAccount)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.WorkingTimeAccount  
**Semantik**: Basis-Zeitintervall (abstrakt)

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ChangedAt | DateTime? | Ja | Zeitpunkt der Änderung |
| ChangedBy | string | Ja | Geändert von |
| Comment | string | Ja | Kommentar |
| CreatedAt | DateTime | Nein | Erstellungszeitpunkt |
| CreatedBy | string | Ja | Erstellt von |
| Duration | TimeSpan | Nein | Dauer |
| End | DateTime? | Ja | Endzeit |
| IsDeleted | bool | Nein | Ist gelöscht |
| IsInCalculation | bool | Nein | In Berechnung |
| OriginalDuration | TimeSpan | Nein | Ursprüngliche Dauer |
| OriginalEnd | DateTime? | Ja | Ursprüngliche Endzeit |
| OriginalStart | DateTime | Nein | Ursprüngliche Startzeit |
| ResourceId | TypedObjectId<IResource> | Nein | Ressource-ID |
| Start | DateTime | Nein | Startzeit |
| WorkingTimeDailyIntervalId | TypedObjectId<IBaseTimeInterval> | Nein | Interval-ID (berechnet) |

### WorkingTimeInterval (WorkingTimeAccount)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.WorkingTimeAccount  
**Semantik**: Arbeitszeit-Intervall

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ProjectQuota | decimal | Nein | Projektquote |
| WorkingTime | decimal | Nein | Arbeitszeit |
| (alle Felder von BaseTimeInterval) | | | |

### BreakTimeInterval (WorkingTimeAccount)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.WorkingTimeAccount  
**Semantik**: Pausenzeit-Intervall

Erbt alle Felder von BaseTimeInterval ohne zusätzliche Felder.

### WorkingTimeAccountEntryType (WorkingTimeAccount - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.WorkingTimeAccount  
**Semantik**: Eintragsart auf dem Arbeitszeitkonto

Enum-Werte: AutomatedCalculation=0, Compensation=1, Payout=2, Correction=3

## UserSection Module

### TicketServer (UserSection)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.UserSection  
**Semantik**: Ticket Server

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AuthenticationMethod | TicketServerAuthenticationMethods | Nein | Authentifizierungsmethode |
| Description | string | Ja | Beschreibung des Ticket Server |
| Type | TicketServerTypes | Nein | Typ des Ticket Servers |
| Url | string | Ja | URL zum Ticket Server |

### TicketProject (UserSection)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.UserSection  
**Semantik**: Projekt eines Ticket Servers

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | string | Ja | ID des Projects |
| Key | string | Ja | Project Key des Projects |
| Name | string | Ja | Name des Projects |
| TicketServer | TicketServer | Nein | Ticket Server des Projects |

### Ticket (UserSection)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.UserSection  
**Semantik**: Ticket

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Id | string | Ja | ID zum Ticket |
| Key | string | Ja | Key zum Ticket |
| Status | string | Ja | Status zum Ticket |
| TicketServer | TicketServer | Nein | Ticket Server |
| Title | string | Ja | Title zum Ticket |

### TicketServerUserCredentials (UserSection)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.UserSection  
**Semantik**: Ticket Server User Credentials

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| UserToken | string | Ja | User PAT oder API Token |
| UserName | string | Ja | Benutzername |

### TicketServerAuthenticationMethods (UserSection - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.UserSection  
**Semantik**: Authentifizierungsmethoden für Ticket Server

Enum-Werte: PersonalAccessToken, BasicAuthWithToken

### TicketServerTypes (UserSection - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.UserSection  
**Semantik**: Typen für Ticket Server

Enum-Werte: Jira, YouTrack

## Logging Module

### LogEntry (Logging)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Logging  
**Semantik**: Beschreibt Änderung an einem Feld

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| NewValue | string | Ja | Neuer Wert (null bei Delete) |
| OldValue | string | Ja | Alter Wert (null bei Create) |
| PropertyName | string | Nein | Name des geänderten Wertes |

### LogMessage (Logging)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Logging  
**Semantik**: Nachricht über Objektänderungen

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| LogEntries | IList<LogEntry> | Nein | Liste mit Änderungseinträgen |
| LogInfos | IList<LogInfo> | Nein | Liste mit Infos für die Nachricht |
| LogObjectType | LogObjectType | Nein | Typ der Nachrichtenquelle |
| MessageType | LogMessageType | Nein | Typ der Nachricht |
| SourceObjectId | int? | Ja | ID des auslösenden Objekts |
| Timestamp | DateTime | Nein | Zeitstempel der Erzeugung |
| UserLogin | string | Ja | Login des auslösenden Nutzers |

### LogInfo (Logging)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Logging  
**Semantik**: Zusätzliche Daten für LogMessage

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Key | string | Ja | Key für den Eintrag |
| Name | string | Ja | Name für Anzeige |
| Value | string | Ja | Wert |

### LogMessageType (Logging - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Logging  
**Semantik**: Operation bei der Lognachricht erzeugt wurde

Enum-Werte: Updated=0, Created=1, Deleted=2

### LogObjectType (Logging - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain.Logging  
**Semantik**: Typ des Objekts für LogMessage

Enum-Werte: PlanningItem=0

### SystemRequestState (System Management - Enum)

**Package**: Com.QueoFlow.Barbuda.Core.Domain  
**Semantik**: Status der Systemanforderung

Enum-Werte: Requested=0, Created=1, Failure=2

---

# Domaininterfaces

## Core Interfaces

### IEntity (Core)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Base interface that provides ObjectId for entities

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AddressId | ObjectId | Nein | ID sowie Konnektor ID dieser Entität |

### IResource (Core)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a resource (person/worker) in the system

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CalendarBid | Guid | Nein | Id des Kalenders die der Ressource zugeordnet ist |
| CompleteName | string | Nein | Vollständigen Namen einer Resource |
| Department | IDepartment | Nein | Zugeordnete Abteilung |
| ExternalCosts | decimal | Nein | Angebotskosten der Ressource |
| ExternalId | string | Nein | Externe Id der Ressource |
| Forename | string | Nein | Vorname |
| InternalCosts | decimal | Nein | Kalkulatorischen Kosten der Ressource |
| IsActive | bool | Nein | Ob die Resource aktiv ist |
| ProjectQuota | decimal | Nein | Project quota of the resource |
| ResourceId | TypedObjectId<IResource> | Nein | ID sowie Konnektor ID dieser Ressource |
| ResourceType | IResourceType | Nein | Der Ressourcentyp der Ressource |
| Surename | string | Nein | Nachname |
| Team | ITeam | Nein | Der Type der Resource (get/set) |
| UserName | string | Nein | Namen des Nutzers für die Resource (get/set) |
| WeekCapacity | double | Nein | Maximal planbaren Stunden pro Woche (get/set) |
| WeeklyHoursOfWork | decimal | Nein | Maximum hours of work |
| WorkingTimeAccountingLimitId | int | Nein | ID for the limit for working time accounting |

### IProject (Core)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a project in the system

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ActualCosts | decimal | Nein | Berechnete Summe aller aktuell angefallen Kosten aller Vorgänge |
| BudgetGroupId | TypedObjectId<IBudgetGroup> | Nein | Budget group ID |
| BudgetSum | decimal | Nein | Berechnete Summe alle Budgets in den Projektvorgängen |
| BusinessPartnerId | TypedObjectId<IBusinessPartner> | Nein | Der Kunde, zu welchem das Projekt zugeordnet ist |
| CostUnit | string | Nein | Kostenstelle |
| CustomerName | string | Nein | Kundennamen |
| Description | string | Nein | Projektbeschreibung |
| FinishDate | DateTime? | Ja | Zieldatum für das Projekt (get/set) |
| Folder | string | Nein | Pfad zum Projektfolder (get/set) |
| IsActive | bool | Nein | Ob das Projekt aktiv ist (get/set) |
| IsProductive | bool | Nein | Whether project is productive |
| IsTimeRegistrationAllowed | bool | Nein | Ob die Zeiterfassung erlaubt ist (get/set) |
| Memo | string | Nein | Memo für das Projekt |
| ModuleField | string | Nein | Modulefeld (get/set) |
| Name | string | Nein | Name des Projektes |
| PlannedCosts | decimal | Nein | Berechnete Summer aller geplanter Kosten aller Vorgänge |
| Priority | int | Nein | Priorität des Projekts |
| Probability | int | Nein | Wahrscheinlichkeit des Projekts |
| ProjectContactId | TypedObjectId<IContact> | Nein | Id des Ansprechparters für das Projekt |
| ProjectGroup | string | Nein | Returns the ProjectGroup |
| ProjectId | TypedObjectId<IProject> | Nein | Id und Konnektor Id des Projektes |
| ProjectManagementEffort | decimal | Nein | Projektmanagementaufwand |
| ProjectManagerId | TypedObjectId<IResource> | Nein | String-Id des ProjektManagers |
| ProjectNumber | string | Nein | Nummer des Projektes |
| ProjectType | IProjectType | Nein | Returns the project type |
| ProjectTypeName | string | Nein | Projekttyp |
| StartDate | DateTime? | Ja | Startdatum (get/set) |
| Status | ProjectStatus | Nein | PlanStatus des Projekts |

### IProjectTask (Core)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a project task/subtask

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Calculation | string | Nein | Berechnungsart (z.B. VB oder BU) |
| ChangedAt | DateTime? | Ja | When the project task was changed |
| ChangedBy | string | Nein | Login of user, who changed the project task |
| CreatedAt | DateTime? | Ja | When the project task was created |
| CreatedBy | string | Nein | Login of user, who creates the project task |
| Description | string | Nein | Beschreibung (Dimensiontext) des Vorgangs |
| EndDate | DateTime | Nein | Endatum des Vorgangs |
| EstimatedTime | double | Nein | Estimated time to complete this task |
| ExplicitTimeTrackingResourceIds | IList<TypedObjectId<IResource>> | Nein | Resources which can explicit use time tracking at this task |
| ExternalCostsActual | decimal | Nein | Actual external costs (not persisted) |
| ExternalCostsEstimated | decimal | Nein | Estimated external costs |
| ExternalCostsOffered | decimal | Nein | External costs offered in a quote |
| ExternalInformations | string | Nein | Externe Informationen |
| IncurredCosts | decimal | Nein | Bisher entstandene Kosten |
| OfferedPriceType | OfferPriceType | Nein | Type des Angebotenen Preises |
| OverallPrice | double | Nein | Gesamtpreis (Preis pro Einheit * Anzahl Einheiten) |
| ParentTask | IProjectTask | Nein | Elternelement ist Task, ansonsten NULL |
| PerformedEffort | double | Nein | Bereits geleisteten Aufwand eine Vorganges |
| PlannedCosts | double | Nein | Geplante Kosten |
| PlannedHours | double | Nein | Geplanter Aufwand in Stunden |
| PlannedTime | double | Nein | Geplante Zeit |
| PlannedTimeUnit | PlannedTimeUnit | Nein | Einheit in welcher die geplanten Zeit angegeben wird |
| PlanStatus | ProjectTaskStatus | Nein | PlanStatus des Vorgangs |
| Position | int | Nein | Position des Vorgangs in der Liste aller Vorgänge des Projektes |
| PositionTyp | string | Nein | Positionstyp |
| PricePerUnit | decimal | Nein | Price per unit offered in a quote |
| PricePerUnitActual | decimal | Nein | Price per unit based on prices of resources in recorded times (not persisted) |
| PricePerUnitEstimated | decimal | Nein | Estimated price per unit |
| PricePerUnitPlanned | decimal | Nein | Price per unit based on calculation prices of planned resources (not persisted) |
| Probability | int | Nein | Wahrscheinlichkeit des Vorgangs |
| Project | IProject | Nein | Zugehöriges Projekt |
| ProjectTaskId | TypedObjectId<IProjectTask> | Nein | Id und Konnektor Id der Unteraufgabe |
| ProjectTaskType | IProjectTaskType | Nein | Returns the ProjectTaskType |
| QuantityEffortEstimated | decimal | Nein | Returns estimated effort |
| QuantityEffortOffered | decimal | Nein | Returns effort quantity offered in a quote |
| QunatityEffortActual | decimal | Nein | Returns actual effort (not persisted) |
| RemainingHours | double | Nein | Zeit die der Nutzer buchen darf (get/set) |
| StartDate | DateTime | Nein | Startdatum des Vorgangs |
| Status | StatusProjectTask | Nein | Status of the project task |
| TaskName | string | Nein | Name der Unteraufgabe |
| TaskTypeName | string | Nein | Namen des TaskTypes für den Vorgang |
| TimeTrackingStatus | TimeTrackingStatus | Nein | PlanStatus der Zeiterfassung (get/set) |

### IAbsence (Core)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents an absence entry for a resource

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AbsenceId | TypedObjectId<IAbsence> | Nein | Id der Abwesenheit |
| AbsenceReason | string | Nein | Der Grund der Abwesenheit |
| AbsenceType | AbsenceType | Nein | Typ der Abwesenheit |
| Duration | TimeSpan | Nein | Dauer der Abwesenheit in Tagen |
| EndDate | DateTime | Nein | Enddatum des Abwesenheitszeitraums |
| EndsWithHalfDay | bool | Nein | Ob die Abwesenheit mit einem halben Tag endet |
| ResourceId | TypedObjectId<IResource> | Nein | Id der Resource für welche die Abwesenheit ist |
| StartDate | DateTime | Nein | Startdatum des Abwesenheitszeitraums |
| StartsWithHalfDay | bool | Nein | Ob die Abwesenheit mit einem halben Tag beginnt |

## Organization Interfaces

### ITeam (Organization)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a team that resources belong to

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Color | Color | Nein | Die Farbe des Teams |
| Name | string | Nein | Namen des Teams |
| ShortName | string | Nein | Kürzel des Teams |
| SortingNumber | short | Nein | Sortierungsnummer für das Sortieren der Teams |
| TeamId | TypedObjectId<ITeam> | Nein | ID des Teams |
| TextColor | Color | Nein | Die Textfarbe für das Team |
| Unit | IUnit | Nein | Die Unit des Teams |

### IDepartment (Organization)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a department

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Color | Color | Nein | Die Farbe der Abteilung |
| Name | string | Nein | Namen der Abteilung |
| ShortName | string | Nein | Kürzel der Abteilung |
| DepartmentId | TypedObjectId<IDepartment> | Nein | ID der Abteilung |
| TextColor | Color | Nein | Die Textfarbe für die Abteilung |

### IUnit (Organization)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a unit that teams belong to

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Name | string | Nein | Namen der Unit |
| UnitId | TypedObjectId<IUnit> | Nein | ID der Unit |

### IResourceType (Organization)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Describes a resource type

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Name | string | Nein | Gets the name |
| ResourceTypeId | TypedObjectId<IResourceType> | Nein | Gets the Id |
| ShortName | string | Nein | Gets the short name |
| WorkingTimeAccountingState | WorkingTimeAccountingState | Nein | Gets the WorkingTimeAccountingState |

### IGenericTeamResource (Resource Extension)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Marker interface for generic team resources

*Erbt alle Eigenschaften von IResource ohne zusätzliche Felder*

### ITeamResource (Resource Extension)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a team resource with additional team properties

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AssociatedResources | IList<IResource> | Nein | Die Liste der dazugehörigen Resourcen |
| TeamColor | Color | Nein | Farbe des Teams |
| TextColor | Color | Nein | Farbe des Textes für ein Team |
| (alle Felder von IResource) | | | |

## Business Partner Interfaces

### IBusinessPartner (Business Partners)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a business partner (customer/supplier)

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CustomerId | TypedObjectId<IBusinessPartner> | Nein | ID sowie Konnektor ID dieser Ressource |
| IsActive | bool | Nein | Ob der Kunde aktiv ist |
| CustomerNumber | string | Nein | Die Kundennummer |
| DeliveryAddress | IPostalAddress | Nein | Lieferadresse |
| Email | string | Nein | E-Mail |
| Fax | string | Nein | Faxnummer |
| Folder | string | Nein | Kundenordner |
| InvoiceAddress | IPostalAddress | Nein | Rechnungsadresse |
| Mobilephone | string | Nein | Mobiltelefonnummer |
| Name | string | Nein | Der Name des Kunden |
| Name2 | string | Nein | Additional name property |
| PmEffort | double? | Ja | Zugeordnetes Buchungskonto |
| PostalAddress | IPostalAddress | Nein | Anschrift |
| PrimaryContact | TypedObjectId<IContact> | Nein | Primärer Ansprechpartner |
| Salutation | string | Nein | Anrede |
| Telephone | string | Nein | Telefonnummer |
| Website | string | Nein | Website |

### ICustomer (Business Partners)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.BusinessPartners  
**Semantik**: Describes a customer

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BusinessPartner | IBusinessPartner | Nein | Returns the business partner |
| CustomerId | TypedObjectId<ICustomer> | Nein | Returns the typed object id of the customer |
| IsActive | bool | Nein | Returns true if customer is active, otherwise false |

### ISupplier (Business Partners)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.BusinessPartners  
**Semantik**: Describes a supplier

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BusinessPartner | IBusinessPartner | Nein | Returns the business partner |
| SupplierId | TypedObjectId<ISupplier> | Nein | Returns the typed object id of the supplier |
| IsActive | bool | Nein | Returns true if supplier is active, otherwise false |

### IContact (Business Partners)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a contact person

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AddressId | ObjectId | Nein | Id der Adresse |
| BusinessPartner | IBusinessPartner | Nein | BusinessPartner zu dem der Ansprechpartner gehört (get/set) |
| ContactId | TypedObjectId<IContact> | Nein | Komplette ObjectId des Ansprechpartners |
| Division | string | Nein | Abteilung |
| Fax | string | Nein | Faxnummer des Ansprechpartners |
| FirstName | string | Nein | Vornamen |
| FullName | string | Nein | Kompletten Namen |
| Group | string | Nein | Gruppe (GF, Marketing, etc.) des Ansprechpartners |
| Id | int | Nein | Id |
| LastName | string | Nein | Nachnamen |
| LetterSalutation | string | Nein | Briefanrede |
| Mail | string | Nein | Email |
| Mobile | string | Nein | Mobilnummer des Ansprechpartners |
| Phone | string | Nein | Telefonnummer des Ansprechpartners |
| Position | string | Nein | Position des Ansprechpartners |
| Salutation | string | Nein | Anrede |
| Title | string | Nein | Zusätzlichen Titel |

### ICustomerContact (Business Partners)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents customer correspondence/contact

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AcquisitionDate | DateTime? | Ja | Datum der Korrespondenz (get/set) |
| CustomerContactId | ObjectId | Nein | Id der Korrespondenz als ObjectId |
| Mandant | int | Nein | Mandanten |
| Name | string | Nein | Namen der Korrespondenz (get/set) |
| Origin | int | Nein | Herkunft (get/set) |
| PositionType | string | Nein | Positionstyp (zb KT für Kontakt) (get/set) |
| Processor | string | Nein | Bearbeiter der Korrespondenz (get/set) |
| ProjectId | int? | Ja | Id des zugehöriges Projektes (get/set) |
| ReferencePerson | IContact | Nein | Ansprechpartner (get/set) |
| ReferencePersonName | string | Nein | Ansprechpartnernamen (get/set) |
| Status | CustomerContactStatus | Nein | PlanStatus (get/set) |
| TaskType | string | Nein | Vorgangsart (get/set) |
| Text | string | Nein | Text der Korrespondenz (get/set) |

### ICustomerPreview (Business Partners)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for objects that only provide preview data for a customer

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CustomerId | ObjectId | Nein | Die ObjectId des Kunden |
| CustomerNumber | string | Nein | Die Kundennummer |
| Name | string | Nein | Der Name des Kunden |

## Financial/Accounting Interfaces

### ICostUnit (Financial/Accounting)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for cost units

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AdressName | string | Nein | Namen des mit der Kostenstelle verbundenen Kunden |
| CostUnitId | ObjectId | Nein | Id des Kostenträgers |
| CostUnitIdStr | string | Nein | CostUnitId as string |
| IsActive | bool | Nein | Active flag |
| Name | string | Nein | Namen der Kostenstelle |

### ICostCenter (Financial/Accounting)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for cost centers

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| CostCenterId | ObjectId | Nein | Id der Kostenstelle |
| CostCenters | IList<ICostCenter> | Nein | Liste der untergeordneten Kostenstellen |
| GroupId | string | Nein | Gruppen Id der Kostenstelle |
| Name | string | Nein | Namen der Kostenstelle |

### ICurrency (Financial/Accounting)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for currency information

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ExchangeRate | decimal | Nein | Umrechnungskurs |
| IsoCode | string | Nein | Währungscode |

### ITaxCode (Financial/Accounting)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for tax codes

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Code | int | Nein | Steuercode |
| Name | string | Nein | Name |
| TaxRate | double | Nein | Steuersatz |

### IBaseAccount (Financial/Accounting)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Accounting  
**Semantik**: Base interface for accounts

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AccountId | TypedObjectId<IBaseAccount> | Nein | Account ID |
| AccountNumber | string | Nein | Account number |
| IsActive | bool | Nein | Whether account is active |
| Name | string | Nein | Account name |

### IGeneralLedgerAccount (Financial/Accounting)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Accounting  
**Semantik**: Interface for general ledger accounts

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AccountType | string | Nein | Account type |
| TaxCode | ITaxCode | Nein | Associated tax code |
| (alle Felder von IBaseAccount) | | | |

## Address Interfaces

### IPostalAddress (Address)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for postal addresses

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AddressAddition | string | Nein | Adresszusatz |
| City | string | Nein | Stadt |
| Country | string | Nein | Land |
| PostalCode | string | Nein | Postleitzahl |
| Street | string | Nein | Straße und die Hausnummer |

### ILetterAddress (Address)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Address for letter templates

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AddressFormat | IAddressFormat | Nein | Adressformat (get/set) |
| City | string | Nein | Stadt (get/set) |
| Company | string | Nein | Firma (get/set) |
| Company2 | string | Nein | Firma 2 (get/set) |
| Country | string | Nein | Land (get/set) |
| Department | string | Nein | Abteilung (get/set) |
| FamilyName | string | Nein | Familienname (get/set) |
| Name | string | Nein | Name (get/set) |
| PostSalutation | string | Nein | Nach der Anrede? (get/set) |
| Salutation | string | Nein | Anrede (get/set) |
| Street | string | Nein | Strasse (get/set) |
| Title | string | Nein | Titel (get/set) |
| Zip | string | Nein | Postleitzahl (get/set) |

### IAddress (Address)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for addresses based on Sage table structure

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AddressAddition | string | Nein | Adresszusatz (get/set) |
| City | string | Nein | Stadt (get/set) |
| Country | string | Nein | Land (get/set) |
| CountryShortName | string | Nein | Länderkürzel (get/set) |
| Mail | string | Nein | E-Mail (get/set) |
| Name1 | string | Nein | Namensteil 1 (get/set) |
| Name2 | string | Nein | Namensteil 2 (get/set) |
| Salutation | string | Nein | Anrede (get/set) |
| Street | string | Nein | Strasse (get/set) |
| Zip | string | Nein | Postleitzahl (get/set) |
| (erbt von IEntity) | | | |

## Time Tracking Interfaces

### IRecordedTime (Time Tracking)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for recorded time entries

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Activity | string | Nein | Aktivität/Bemerkung zu diesem Zeiteintrag (get/set) |
| CreateDate | DateTime | Nein | Zeit der Erstellung des Zeiteintrages (get/set) |
| EndTime | DateTime | Nein | Endzeit der Zeiterfassungseintrag |
| Hours | double | Nein | Erfasste Zeit in Stunden (get/set) |
| ModuleField | string | Nein | Modulefeld des Zeiteintrags (get/set) |
| Project | IProject | Nein | Projekts für welches Zeit erfasst wurde (get/set) |
| ProjectTask | IProjectTask | Nein | Der Projektvorgang (get/set) |
| RecordDate | DateTime | Nein | Aufnahmedatum des Eintrages (get/set) |
| RecordedTimeId | ObjectId | Nein | ObjectId des Zeiteintrags |
| ResourceId | TypedObjectId<IResource> | Nein | Id der Resource (get/set) |
| UpdateDate | DateTime | Nein | Zeit wann zuletzt der Zeiteintrag aktualisiert wurde (get/set) |

### ISimpleRecordedTime (Time Tracking)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for readonly recorded time entries

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ProjectId | string | Nein | Id des Projekts für welches Zeit erfasst wurde |
| ProjectName | string | Nein | Projekt für welches die Zeit erfasst wurde |
| ProjectTaskId | string | Nein | Id des Vorgangs |
| RecordDate | DateTime | Nein | Aufnahmedatum des Eintrages |
| RecordedTimeId | ObjectId | Nein | ObjectId des Zeiteintrags |
| ResourceId | string | Nein | Id der Resource |
| TaskName | string | Nein | Name des Tasks für welchen Zeit erfasst wurde |
| Time | decimal | Nein | Erfasste Zeit |

### IPingTime (Time Tracking)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for attendance time tracking

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| EndDate | DateTime | Nein | Datum und die Uhrzeit vom Ende der Anwesenheit |
| ExternalId | int? | Ja | Personalnummer der Ressource (get/set) |
| Session | Guid | Nein | Session |
| StartDate | DateTime | Nein | Datum und die Uhrzeit vom Start der Anwesenheit |
| Username | string | Nein | ID der Resource zu der der Eintrag gehört |

## Working Time Account Interfaces

### IWorkingTimeAccountEntry (Working Time Account)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Semantik**: Working time account entry

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AbsenceId | TypedObjectId<IAbsence> | Nein | Absence ID |
| CalculationRangeEnd | DateTime | Nein | Calculation range end |
| CalculationRangeStart | DateTime | Nein | Calculation range start |
| ChangedAt | DateTime? | Ja | When changed |
| ChangedBy | string | Nein | Who changed |
| Comment | string | Nein | Comment |
| CreatedAt | DateTime | Nein | When created |
| CreatedBy | string | Nein | Who created |
| Duration | TimeSpan | Nein | Duration |
| EntryType | WorkingTimeAccountEntryType | Nein | Entry type |
| HasChangedData | bool | Nein | Has changed data |
| IsApproved | bool | Nein | Is approved |
| IsChangedByHead | bool | Nein | Is changed by head |
| ProjectQuotaActual | decimal | Nein | Actual project quota |
| ProjectQuotaToReach | decimal | Nein | Project quota to reach |
| RecordedProductiveProjectTime | TimeSpan | Nein | Recorded productive project time |
| ResourceId | TypedObjectId<IResource> | Nein | Resource ID |
| WorkingTimeAccountEntryId | TypedObjectId<IWorkingTimeAccountEntry> | Nein | Working time account entry ID |
| WorkingTimeToReach | TimeSpan | Nein | Working time to reach |

### IWorkingTimeAccountConfiguration (Working Time Account)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Semantik**: Working time account configuration

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| LowerLimitFactor | decimal | Nein | Lower limit factor |
| LowerWarningFactor | decimal | Nein | Lower warning factor |
| UpperLimitFactor | decimal | Nein | Upper limit factor |
| UpperWarningFactor | decimal | Nein | Upper warning factor |
| UserCanModifyIntervalsInCalculation | bool | Nein | User can modify intervals in calculation |
| UserCanModifyIntervalsToDaysInThePast | int | Nein | User can modify intervals to days in the past |

### IBaseTimeInterval (Working Time Account)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Semantik**: Base interface for time intervals

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| ChangedAt | DateTime? | Ja | When changed |
| ChangedBy | string | Nein | Who changed |
| Comment | string | Nein | Comment |
| CreatedAt | DateTime | Nein | When created |
| CreatedBy | string | Nein | Who created |
| Duration | TimeSpan | Nein | Duration |
| End | DateTime? | Ja | End time |
| IsDeleted | bool | Nein | Is deleted |
| IsInCalculation | bool | Nein | Is in calculation |
| OriginalDuration | TimeSpan | Nein | Original duration |
| OriginalEnd | DateTime? | Ja | Original end |
| OriginalStart | DateTime | Nein | Original start |
| ResourceId | TypedObjectId<IResource> | Nein | Resource ID |
| Start | DateTime | Nein | Start time |
| WorkingTimeDailyIntervalId | TypedObjectId<IBaseTimeInterval> | Nein | Working time daily interval ID |

### IWorkingTimeInterval (Working Time Account)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Semantik**: Working time interval

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| WorkingTime | decimal | Nein | Working time |
| ProjectQuota | decimal | Nein | Project quota |
| (alle Felder von IBaseTimeInterval) | | | |

### IBreakTimeInterval (Working Time Account)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Semantik**: Break time interval

*Erbt alle Eigenschaften von IBaseTimeInterval ohne zusätzliche Felder*

### IWorkingTimeAccountPayoutEntry (Working Time Account)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Semantik**: Describes a payout entry of a resource working time account

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BarbudaReferenceDate | DateTime | Nein | Barbuda reference date |
| Duration | decimal | Nein | Duration for the correction entry |
| ExternalPostingDate | DateTime? | Ja | Posting date of the external system |
| PersonnelNumber | string | Nein | Personnel number of a resource |
| ResourceName | string | Nein | Name of the resource |
| TotalDuration | decimal | Nein | Total duration of the working time account |

## Issue Management Interfaces

### IIssue (Issue Management)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for issues

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Assignee | string | Nein | Namen des Issues |
| Description | string | Nein | Namen des Issues |
| IssueId | ObjectId | Nein | Id des Issues |
| Key | string | Nein | Namen des Issues |
| Status | string | Nein | PlanStatus des Issues |
| Summary | string | Nein | Namen des Issues |
| TimeEstimatedInHours | double | Nein | Geschätzte Zeit in Stunden (get/set) |
| TimeSpentInHours | double | Nein | Gebuchte Zeit in Stunden (get/set) |
| Type | string | Nein | Typ des Issues |
| Url | string | Nein | URL des Issues |

### IIssueProject (Issue Management)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for issue projects

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| IssueProjectId | ObjectId | Nein | IssueProjectId des IssueProject |
| Key | string | Nein | Key des IssueProject |
| Name | string | Nein | Namen des IssueProject |

### ISprint (Issue Management)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for sprint description

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BoardId | int | Nein | Id des Boards (get/set) |
| Name | string | Nein | Namen des Sprints |
| SprintId | ObjectId | Nein | Id des Sprints |
| State | string | Nein | Zustand |

### IIssueConnectorCredentials (Issue Management)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for issue connector credentials

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Login | string | Nein | IssueConnector Login |
| Password | string | Nein | IssueConnector Password |
| User | User | Nein | Nutzer |

## Document Interfaces

### IDocument (Documents)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Documents  
**Semantik**: Represents an interface for documents/document information

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BusinessId | Guid | Nein | Document business identifier |
| CreateDate | DateTime | Nein | Create date |
| Creator | string | Nein | Creator |
| DocumentMetaData | XmlDocument | Nein | Document meta data |
| DocumentType | DocumentType | Nein | Type of the document |
| FileName | string | Nein | Name of the file |
| FileSize | long | Nein | Size of the file |
| RelatedEntityId | string | Nein | Related entity identifier |
| RelatedEntityTypeName | string | Nein | Name of the related entity type |
| SourceFile | string | Nein | SourceFile/FilePath of a Document |

### ITicketServer (User Section)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.UserSection  
**Semantik**: Interface for ticket server

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Description | string | Nein | Beschreibung des Ticket Server (get/set) |
| Url | string | Nein | URL zum Ticket Server (get/set) |

## Project-Related Interfaces

### IProjectType (Project-Related)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for project types

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| IsActive | bool | Nein | Whether project type is active |
| IsRelevantForProjectQuota | bool | Nein | Whether relevant for project quota |
| Name | string | Nein | Name of project type |
| ProjectTypeId | TypedObjectId<IProjectType> | Nein | Project type ID |

### IProjectState (Project-Related)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents the status a project is currently in within the process

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Description | string | Nein | Beschreibung vom PlanStatus |
| IsActive | bool | Nein | Ob der PlanStatus momentan verwendet werden kann |
| Name | string | Nein | Namen vom PlanStatus |

### IProjectTaskType (Project-Related)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Projects  
**Semantik**: Interface for the project task type

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| Name | string | Nein | Name of the task type |
| IsActive | bool | Nein | Whether the task type can actually be used |
| PricePerHour | decimal | Nein | Standard price per hour for this task type |
| ProjectTaskTypeId | TypedObjectId<IProjectTaskType> | Nein | Typed object id of the project task typed |

### IBudgetGroup (Project-Related)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Projects  
**Semantik**: Interface for budget groups

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| BudgetGroupId | TypedObjectId<IBudgetGroup> | Nein | Budget group ID |
| IsActive | bool | Nein | Whether budget group is active |
| Name | string | Nein | Budget group name |

## Other Interfaces

### IAccount (Other)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for accounts

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AccountId | ObjectId | Nein | Id des Kontos |
| AccountNumber | string | Nein | Kontonummer |
| AccountType | string | Nein | Kontenart (nur für Sachkonten) |
| IsTaxRateFixed | bool | Nein | Ob der Steuersatz fest ist oder durch den Nutzer definiert werden kann |
| Name | string | Nein | Namen des Kontos |
| TaxCode | int? | Ja | TaxCode |
| TaxRate | double? | Ja | Steuersatz des Kontos |

### ICreditor (Other)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Interface for creditors

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| AccountNumber | string | Nein | Konto des Kunden |
| CreditorId | ObjectId | Nein | ID sowie Konnektor ID dieses Creditors |
| CreditorNumber | string | Nein | Kundennummer |
| Name | string | Nein | Name des Kunden |

### IProjectTaskTime (Other)

**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Semantik**: Represents a time specification for a project task

| Feld | Typ | Nullable | Beschreibung |
|------|-----|----------|--------------|
| IsTimeRegistrationAllowed | bool | Nein | Ob die Zeiterfassung für diesen Zeiteintrag möglich ist |
| PlannedTimeInHours | double | Nein | Zugelassene Buchungszeit in Stunden |
| ProjectTaskId | TypedObjectId<IProjectTask> | Nein | Id des ProjectTask |
| ProjectTaskTimeId | ObjectId | Nein | ObjectId des ProjectTaskTimes |
| ResourceId | TypedObjectId<IResource> | Nein | Dem Zeiteintrag zugeordnete ResourceId |
| StartDate | DateTime? | Ja | Anfangsdatum der Zeitvorgabe (get/set) |

---

## Zusammenfassung

Diese Dokumentation umfasst alle Domainentitäten und -interfaces aus dem Barbuda.Core Modul. Die Architektur zeigt eine klare Trennung zwischen:

1. **Domainentitäten (Klassen)**: Konkrete Implementierungen der Geschäftslogik in verschiedenen Modulen (Security, Billing, Projectplanning, etc.)
2. **Domaininterfaces**: Abstrakte Schnittstellendefinitionen für die Geschäftsobjekte

Die Struktur folgt Domain-Driven Design Prinzipien mit:
- Klarer Modularisierung nach Geschäftsbereichen
- Verwendung von TypedObjectId<T> für typsichere Referenzen
- Interface-basierte Abstraktion für Flexibilität
- NHibernate ORM für Persistierung
- Spring.NET für Dependency Injection

Die Dokumentation bietet eine vollständige Referenz aller Felder, Typen, Nullable-Status und Beschreibungen für jede Entität und jedes Interface im Barbuda.Core Modul.