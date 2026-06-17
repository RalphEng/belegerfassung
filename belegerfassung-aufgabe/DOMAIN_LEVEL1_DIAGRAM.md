# Domain Level 1 - Interfaces und Entitäten Übersicht

## Übersicht

Diese Datei dokumentiert alle Domaininterfaces und -entitäten im Package `Com.QueoFlow.Barbuda.Core.Components.Entities`. Die Analyse basiert auf dem tatsächlichen Quellcode und zeigt die komplette Struktur der Domain-Schicht.

## Domain Interfaces

### Core/Base Module

#### IEntity
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `AddressId`: ObjectId

---

### Resources Module

#### IResource
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ResourceId`: TypedObjectId<IResource>
- `Forename`: string
- `Surename`: string
- `CompleteName`: string
- `UserName`: string
- `WeekCapacity`: double
- `WeeklyHoursOfWork`: decimal
- `IsActive`: bool
- `Team`: ITeam
- `Department`: IDepartment
- `ResourceType`: IResourceType
- `ExternalCosts`: decimal
- `InternalCosts`: decimal
- `ProjectQuota`: decimal
- `WorkingTimeAccountingLimitId`: int
- `CalendarBid`: Guid
- `ExternalId`: string

#### ITeam
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `TeamId`: TypedObjectId<ITeam>
- `Name`: string
- `ShortName`: string
- `Color`: Color
- `TextColor`: Color
- `SortingNumber`: short
- `Unit`: IUnit

#### IDepartment
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `DepartmentId`: TypedObjectId<IDepartment>
- `Name`: string
- `ShortName`: string
- `Color`: Color
- `TextColor`: Color

#### IUnit
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `UnitId`: TypedObjectId<IUnit>
- `Name`: string

#### IResourceType
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ResourceTypeId`: TypedObjectId<IResourceType>
- `Name`: string
- `ShortName`: string
- `WorkingTimeAccountingState`: WorkingTimeAccountingState

#### IGenericTeamResource
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- Erbt von IResource

#### ITeamResource
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- Erbt von IResource

---

### Projects Module

#### IProject
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ProjectId`: TypedObjectId<IProject>
- `Name`: string
- `ProjectNumber`: string
- `Description`: string
- `StartDate`: DateTime?
- `FinishDate`: DateTime?
- `IsActive`: bool
- `IsTimeRegistrationAllowed`: bool
- `IsProductive`: bool
- `Priority`: int
- `Probability`: int
- `BusinessPartnerId`: TypedObjectId<IBusinessPartner>
- `ProjectManagerId`: TypedObjectId<IResource>
- `ProjectContactId`: TypedObjectId<IContact>
- `ProjectType`: IProjectType
- `ProjectTypeName`: string
- `BudgetGroupId`: TypedObjectId<IBudgetGroup>
- `CostUnit`: string
- `ProjectGroup`: string
- `ProjectManagementEffort`: decimal
- `Folder`: string
- `CustomerName`: string
- `Status`: ProjectStatus
- `Memo`: string
- `ModuleField`: string
- `ActualCosts`: decimal
- `BudgetSum`: decimal
- `PlannedCosts`: decimal

#### IProjectTask
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ProjectTaskId`: TypedObjectId<IProjectTask>
- `TaskName`: string
- `Description`: string
- `StartDate`: DateTime
- `EndDate`: DateTime
- `EstimatedTime`: double
- `PlannedHours`: double
- `PlannedTime`: double
- `PlannedTimeUnit`: PlannedTimeUnit
- `PerformedEffort`: double
- `RemainingHours`: double
- `Status`: StatusProjectTask
- `PlanStatus`: ProjectTaskStatus
- `TimeTrackingStatus`: TimeTrackingStatus
- `PricePerUnit`: decimal
- `PricePerUnitActual`: decimal
- `PricePerUnitEstimated`: decimal
- `PricePerUnitPlanned`: decimal
- `QuantityEffortOffered`: decimal
- `QuantityEffortEstimated`: decimal
- `QunatityEffortActual`: decimal
- `ExternalCostsOffered`: decimal
- `ExternalCostsEstimated`: decimal
- `ExternalCostsActual`: decimal
- `OfferedPriceType`: OfferPriceType
- `OverallPrice`: double
- `PlannedCosts`: double
- `IncurredCosts`: decimal
- `Project`: IProject
- `ProjectTaskType`: IProjectTaskType
- `TaskTypeName`: string
- `ParentTask`: IProjectTask
- `ExplicitTimeTrackingResourceIds`: IList<TypedObjectId<IResource>>
- `Position`: int
- `PositionTyp`: string
- `Calculation`: string
- `Probability`: int
- `ExternalInformations`: string
- `CreatedBy`: string
- `CreatedAt`: DateTime?
- `ChangedBy`: string
- `ChangedAt`: DateTime?

#### IProjectType
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ProjectTypeId`: TypedObjectId<IProjectType>
- `Name`: string
- `IsActive`: bool
- `IsRelevantForProjectQuota`: bool

#### IProjectTaskType
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Projects  
**Felder**:
- `ProjectTaskTypeId`: TypedObjectId<IProjectTaskType>
- `Name`: string
- `IsActive`: bool
- `PricePerHour`: decimal

#### IBudgetGroup
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Projects  
**Felder**:
- `BudgetGroupId`: TypedObjectId<IBudgetGroup>
- `Name`: string
- `IsActive`: bool

#### IProjectState
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ProjectStateId`: TypedObjectId<IProjectState>
- `Name`: string
- `IsActive`: bool

---

### Absence Module

#### IAbsence
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `AbsenceId`: TypedObjectId<IAbsence>
- `ResourceId`: TypedObjectId<IResource>
- `StartDate`: DateTime
- `EndDate`: DateTime
- `AbsenceReason`: string
- `AbsenceType`: AbsenceType
- `StartsWithHalfDay`: bool
- `EndsWithHalfDay`: bool
- `Duration`: TimeSpan

---

### Time Tracking Module

#### IRecordedTime
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `RecordedTimeId`: ObjectId
- `RecordDate`: DateTime
- `Hours`: double
- `Activity`: string
- `CreateDate`: DateTime
- `UpdateDate`: DateTime
- `EndTime`: DateTime
- `Project`: IProject
- `ProjectTask`: IProjectTask
- `ResourceId`: TypedObjectId<IResource>
- `ModuleField`: string

#### ISimpleRecordedTime
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `RecordedTimeId`: ObjectId
- `RecordDate`: DateTime
- `Hours`: double
- `Activity`: string
- `CreateDate`: DateTime
- `UpdateDate`: DateTime
- `ProjectId`: TypedObjectId<IProject>
- `ProjectTaskId`: TypedObjectId<IProjectTask>
- `ResourceId`: TypedObjectId<IResource>

#### IPingTime
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `PingTimeId`: ObjectId
- `ResourceId`: TypedObjectId<IResource>
- `PingType`: PingType
- `Time`: DateTime

---

### Working Time Account Module

#### IWorkingTimeAccountEntry
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Felder**:
- `WorkingTimeAccountEntryId`: TypedObjectId<IWorkingTimeAccountEntry>
- `ResourceId`: TypedObjectId<IResource>
- `EntryType`: WorkingTimeAccountEntryType
- `Duration`: TimeSpan
- `WorkingTimeToReach`: TimeSpan
- `RecordedProductiveProjectTime`: TimeSpan
- `ProjectQuotaToReach`: decimal
- `ProjectQuotaActual`: decimal
- `CalculationRangeStart`: DateTime
- `CalculationRangeEnd`: DateTime
- `Comment`: string
- `IsApproved`: bool
- `CreatedBy`: string
- `CreatedAt`: DateTime
- `ChangedBy`: string
- `ChangedAt`: DateTime?
- `AbsenceId`: TypedObjectId<IAbsence>
- `HasChangedData`: bool
- `IsChangedByHead`: bool

#### IWorkingTimeAccountConfiguration
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Felder**:
- `WorkingTimeAccountConfigurationId`: TypedObjectId<IWorkingTimeAccountConfiguration>
- `ResourceId`: TypedObjectId<IResource>
- `WorkingTimePerDay`: TimeSpan
- `BreaksPerDay`: IList<IBreakTimeInterval>
- `PlanningRangeWeeks`: int

#### IBaseTimeInterval
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Felder**:
- `IntervalType`: TimeIntervalType
- `From`: TimeSpan
- `To`: TimeSpan

#### IWorkingTimeInterval
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Felder**:
- Erbt von IBaseTimeInterval

#### IBreakTimeInterval
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.WorkingTimeAccount  
**Felder**:
- Erbt von IBaseTimeInterval

---

### Business Partners Module

#### IBusinessPartner
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `CustomerId`: TypedObjectId<IBusinessPartner>
- `Name`: string
- `Name2`: string
- `Salutation`: string
- `PostalAddress`: IPostalAddress
- `DeliveryAddress`: IPostalAddress
- `InvoiceAddress`: IPostalAddress
- `Email`: string
- `Telephone`: string
- `Mobilephone`: string
- `Fax`: string
- `Website`: string
- `IsActive`: bool
- `PrimaryContact`: TypedObjectId<IContact>
- `Folder`: string
- `CustomerNumber`: string
- `PmEffort`: double?

#### IContact
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ContactId`: TypedObjectId<IContact>
- `Id`: int
- `FirstName`: string
- `LastName`: string
- `FullName`: string
- `Title`: string
- `Salutation`: string
- `LetterSalutation`: string
- `Division`: string
- `Position`: string
- `Group`: string
- `Mail`: string
- `Phone`: string
- `Mobile`: string
- `PhonePrivate`: string
- `PhoneVehicle`: string
- `Fax`: string
- `BusinessPartner`: IBusinessPartner
- `AddressId`: ObjectId

#### ICustomer
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.BusinessPartners  
**Felder**:
- `CustomerId`: TypedObjectId<ICustomer>
- `BusinessPartner`: IBusinessPartner
- `IsActive`: bool

#### ISupplier
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.BusinessPartners  
**Felder**:
- `SupplierId`: TypedObjectId<ISupplier>
- `BusinessPartner`: IBusinessPartner
- `IsActive`: bool

#### ICustomerContact
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `CustomerContactId`: TypedObjectId<ICustomerContact>
- `Customer`: ICustomer
- `Contact`: IContact
- `Status`: CustomerContactStatus

#### ICustomerPreview
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `CustomerId`: TypedObjectId<ICustomer>
- `Name`: string
- `CustomerNumber`: string

---

### Accounting Module

#### ICostUnit
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `CostUnitId`: ObjectId
- `CostUnitIdStr`: string
- `Name`: string
- `IsActive`: bool
- `AdressName`: string

#### ICostCenter
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `CostCenterId`: ObjectId
- `Name`: string
- `GroupId`: string
- `CostCenters`: IList<ICostCenter>

#### ICurrency
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `CurrencyId`: TypedObjectId<ICurrency>
- `Code`: string
- `Name`: string
- `Symbol`: string

#### ITaxCode
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `TaxCodeId`: TypedObjectId<ITaxCode>
- `Code`: string
- `Description`: string
- `TaxRate`: decimal

#### IBaseAccount
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Accounting  
**Felder**:
- `AccountId`: TypedObjectId<IBaseAccount>
- `AccountNumber`: string
- `Name`: string

#### IGeneralLedgerAccount
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Accounting  
**Felder**:
- Erbt von IBaseAccount
- `AccountType`: string
- `IsActive`: bool
- `TaxCode`: ITaxCode

---

### Address Module

#### IPostalAddress
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `Street`: string
- `PostalCode`: string
- `City`: string
- `Country`: string
- `AddressAddition`: string

#### ILetterAddress
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `ReceiverLine1`: string
- `ReceiverLine2`: string
- `ReceiverLine3`: string
- `ReceiverLine4`: string
- `ReceiverLine5`: string
- `ReceiverLine6`: string

#### IAddress
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `AddressId`: ObjectId
- `PostalAddress`: IPostalAddress
- `LetterAddress`: ILetterAddress

---

### Issue Management Module

#### IIssue
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `IssueId`: ObjectId
- `Key`: string
- `Summary`: string
- `Description`: string
- `Type`: string
- `Status`: string
- `Assignee`: string
- `Url`: string
- `TimeEstimatedInHours`: double
- `TimeSpentInHours`: double

#### IIssueProject
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `IssueProjectId`: ObjectId
- `Key`: string
- `Name`: string

#### ISprint
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `SprintId`: ObjectId
- `Name`: string
- `State`: string
- `BoardId`: int

#### IIssueConnectorCredentials
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities  
**Felder**:
- `User`: User
- `IssueConnectorUserName`: string
- `IssueConnectorPasswordEncrypted`: string
- `IssueConnectorPasswordDecrypted`: string

---

### Document Module

#### IDocument
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.Documents  
**Felder**:
- `Id`: int
- `BusinessId`: Guid
- `FileName`: string
- `FileSize`: long
- `DocumentType`: DocumentType
- `Creator`: string
- `CreateDate`: DateTime
- `RelatedEntityId`: string
- `RelatedEntityTypeName`: string
- `DocumentMetaData`: XmlDocument
- `SourceFile`: string

---

### User Section Module

#### ITicketServer
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities.UserSection  
**Felder**:
- `Id`: int
- `Name`: string
- `Type`: TicketServerTypes
- `Url`: string
- `IsActive`: bool
- `AuthenticationMethod`: TicketServerAuthenticationMethods
- `ApiKey`: string
- `Username`: string
- `Password`: string

---

## Domain Enumerations

### Enumerations
**Package**: Com.QueoFlow.Barbuda.Core.Components.Entities

- **ProjectStatus**: Enum für Projektstatus
- **StatusProjectTask**: Enum für Aufgabenstatus
- **ProjectTaskStatus**: Enum für Projektaufgabenstatus
- **TimeTrackingStatus**: Enum für Zeiterfassungsstatus
- **AbsenceType**: Enum für Abwesenheitstypen
- **AbsenceDurationType**: Enum für Abwesenheitsdauer
- **CustomerContactStatus**: Enum für Kundenkontaktstatus
- **IssueStatus**: Enum für Issue-Status
- **IssueTyp**: Enum für Issue-Typen
- **OfferPriceType**: Enum für Angebotspreistypen
- **PlannedTimeUnit**: Enum für Zeiteinheiten
- **AddressFieldType**: Enum für Adressfeldtypen
- **WorkingTimeAccountingState**: Enum für Arbeitszeiterfassungsstatus
- **WorkingTimeAccountEntryType**: Enum für Arbeitszeitkonto-Eintragstypen
- **PingType**: Enum für Ping-Typen
- **TimeIntervalType**: Enum für Zeitintervalltypen
- **DocumentType**: Enum für Dokumenttypen
- **TicketServerTypes**: Enum für Ticketserver-Typen
- **TicketServerAuthenticationMethods**: Enum für Authentifizierungsmethoden

---

## UML Klassendiagramm

```mermaid
classDiagram
    %% Core Module
    class IEntity {
        <<interface>>
        +AddressId: ObjectId
    }

    %% Resources Module
    class IResource {
        <<interface>>
        +ResourceId: TypedObjectId~IResource~
        +Forename: string
        +Surename: string
        +CompleteName: string
        +UserName: string
        +WeekCapacity: double
        +WeeklyHoursOfWork: decimal
        +IsActive: bool
        +Team: ITeam
        +Department: IDepartment
        +ResourceType: IResourceType
        +ExternalCosts: decimal
        +InternalCosts: decimal
        +ProjectQuota: decimal
        +CalendarBid: Guid
        +ExternalId: string
    }

    class ITeam {
        <<interface>>
        +TeamId: TypedObjectId~ITeam~
        +Name: string
        +ShortName: string
        +Color: Color
        +TextColor: Color
        +SortingNumber: short
        +Unit: IUnit
    }

    class IDepartment {
        <<interface>>
        +DepartmentId: TypedObjectId~IDepartment~
        +Name: string
        +ShortName: string
        +Color: Color
        +TextColor: Color
    }

    class IUnit {
        <<interface>>
        +UnitId: TypedObjectId~IUnit~
        +Name: string
    }

    class IResourceType {
        <<interface>>
        +ResourceTypeId: TypedObjectId~IResourceType~
        +Name: string
        +ShortName: string
        +WorkingTimeAccountingState: WorkingTimeAccountingState
    }

    %% Projects Module
    class IProject {
        <<interface>>
        +ProjectId: TypedObjectId~IProject~
        +Name: string
        +ProjectNumber: string
        +Description: string
        +StartDate: DateTime?
        +FinishDate: DateTime?
        +IsActive: bool
        +IsProductive: bool
        +Priority: int
        +BusinessPartnerId: TypedObjectId~IBusinessPartner~
        +ProjectManagerId: TypedObjectId~IResource~
        +ProjectType: IProjectType
        +BudgetGroupId: TypedObjectId~IBudgetGroup~
        +Status: ProjectStatus
    }

    class IProjectTask {
        <<interface>>
        +ProjectTaskId: TypedObjectId~IProjectTask~
        +TaskName: string
        +StartDate: DateTime
        +EndDate: DateTime
        +EstimatedTime: double
        +PerformedEffort: double
        +Status: StatusProjectTask
        +Project: IProject
        +ProjectTaskType: IProjectTaskType
        +ParentTask: IProjectTask
    }

    class IProjectType {
        <<interface>>
        +ProjectTypeId: TypedObjectId~IProjectType~
        +Name: string
        +IsActive: bool
        +IsRelevantForProjectQuota: bool
    }

    class IBudgetGroup {
        <<interface>>
        +BudgetGroupId: TypedObjectId~IBudgetGroup~
        +Name: string
        +IsActive: bool
    }

    %% Absence Module
    class IAbsence {
        <<interface>>
        +AbsenceId: TypedObjectId~IAbsence~
        +ResourceId: TypedObjectId~IResource~
        +StartDate: DateTime
        +EndDate: DateTime
        +AbsenceReason: string
        +AbsenceType: AbsenceType
        +Duration: TimeSpan
    }

    %% Time Tracking Module
    class IRecordedTime {
        <<interface>>
        +RecordedTimeId: ObjectId
        +RecordDate: DateTime
        +Hours: double
        +Activity: string
        +Project: IProject
        +ProjectTask: IProjectTask
        +ResourceId: TypedObjectId~IResource~
    }

    %% Working Time Account Module
    class IWorkingTimeAccountEntry {
        <<interface>>
        +WorkingTimeAccountEntryId: TypedObjectId~IWorkingTimeAccountEntry~
        +ResourceId: TypedObjectId~IResource~
        +EntryType: WorkingTimeAccountEntryType
        +Duration: TimeSpan
        +IsApproved: bool
        +AbsenceId: TypedObjectId~IAbsence~
    }

    %% Business Partners Module
    class IBusinessPartner {
        <<interface>>
        +CustomerId: TypedObjectId~IBusinessPartner~
        +Name: string
        +CustomerNumber: string
        +Email: string
        +IsActive: bool
        +PrimaryContact: TypedObjectId~IContact~
        +PostalAddress: IPostalAddress
    }

    class IContact {
        <<interface>>
        +ContactId: TypedObjectId~IContact~
        +FirstName: string
        +LastName: string
        +FullName: string
        +Mail: string
        +Phone: string
        +BusinessPartner: IBusinessPartner
    }

    class ICustomer {
        <<interface>>
        +CustomerId: TypedObjectId~ICustomer~
        +BusinessPartner: IBusinessPartner
        +IsActive: bool
    }

    class ISupplier {
        <<interface>>
        +SupplierId: TypedObjectId~ISupplier~
        +BusinessPartner: IBusinessPartner
        +IsActive: bool
    }

    %% Accounting Module
    class ICostUnit {
        <<interface>>
        +CostUnitId: ObjectId
        +CostUnitIdStr: string
        +Name: string
        +IsActive: bool
    }

    class ICostCenter {
        <<interface>>
        +CostCenterId: ObjectId
        +Name: string
        +GroupId: string
        +CostCenters: IList~ICostCenter~
    }

    %% Address Module
    class IPostalAddress {
        <<interface>>
        +Street: string
        +PostalCode: string
        +City: string
        +Country: string
    }

    %% Issue Management Module
    class IIssue {
        <<interface>>
        +IssueId: ObjectId
        +Key: string
        +Summary: string
        +Status: string
    }

    %% Document Module
    class IDocument {
        <<interface>>
        +Id: int
        +BusinessId: Guid
        +FileName: string
        +FileSize: long
    }

    %% Relationships
    IResource --> ITeam : belongs to
    IResource --> IDepartment : belongs to
    IResource --> IResourceType : has type
    ITeam --> IUnit : belongs to
    
    IProject --> IBusinessPartner : has customer
    IProject --> IResource : has manager
    IProject --> IProjectType : has type
    IProject --> IBudgetGroup : belongs to
    
    IProjectTask --> IProject : belongs to
    IProjectTask --> IProjectTask : parent/child
    
    IAbsence --> IResource : for resource
    
    IRecordedTime --> IProject : on project
    IRecordedTime --> IProjectTask : on task
    IRecordedTime --> IResource : by resource
    
    IWorkingTimeAccountEntry --> IResource : for resource
    IWorkingTimeAccountEntry --> IAbsence : references
    
    IContact --> IBusinessPartner : belongs to
    ICustomer --> IBusinessPartner : references
    ISupplier --> IBusinessPartner : references
    
    IBusinessPartner --> IContact : has primary
    IBusinessPartner --> IPostalAddress : has addresses

    %% Module Colors
    style IEntity fill:#f9f,stroke:#333,stroke-width:2px
    style IResource fill:#bbf,stroke:#333,stroke-width:2px
    style ITeam fill:#bbf,stroke:#333,stroke-width:2px
    style IDepartment fill:#bbf,stroke:#333,stroke-width:2px
    style IUnit fill:#bbf,stroke:#333,stroke-width:2px
    style IResourceType fill:#bbf,stroke:#333,stroke-width:2px
    
    style IProject fill:#bfb,stroke:#333,stroke-width:2px
    style IProjectTask fill:#bfb,stroke:#333,stroke-width:2px
    style IProjectType fill:#bfb,stroke:#333,stroke-width:2px
    style IBudgetGroup fill:#bfb,stroke:#333,stroke-width:2px
    
    style IAbsence fill:#fbb,stroke:#333,stroke-width:2px
    style IRecordedTime fill:#fbb,stroke:#333,stroke-width:2px
    style IWorkingTimeAccountEntry fill:#fbb,stroke:#333,stroke-width:2px
    
    style IBusinessPartner fill:#fbf,stroke:#333,stroke-width:2px
    style IContact fill:#fbf,stroke:#333,stroke-width:2px
    style ICustomer fill:#fbf,stroke:#333,stroke-width:2px
    style ISupplier fill:#fbf,stroke:#333,stroke-width:2px
    
    style ICostUnit fill:#ffb,stroke:#333,stroke-width:2px
    style ICostCenter fill:#ffb,stroke:#333,stroke-width:2px
    
    style IPostalAddress fill:#ffd,stroke:#333,stroke-width:2px
    style IIssue fill:#dff,stroke:#333,stroke-width:2px
    style IDocument fill:#ddf,stroke:#333,stroke-width:2px
```

## Modul-Übersicht mit Farbkodierung

Die Interfaces sind nach Modulen gruppiert und farblich kodiert:

- **Core (Pink)**: Basis-Entitäten
- **Resources (Blau)**: Ressourcen, Teams, Abteilungen
- **Projects (Grün)**: Projekte und Aufgaben
- **Time Management (Rot)**: Abwesenheiten, Zeiterfassung, Arbeitszeitkonto
- **Business Partners (Violett)**: Kunden, Lieferanten, Kontakte
- **Accounting (Gelb)**: Kostenträger, Kostenstellen
- **Address (Hell-Gelb)**: Adressen
- **Issue Management (Cyan)**: Issues und Tickets
- **Documents (Hell-Blau)**: Dokumente

## Zusammenfassung

Das Domain-Modell zeigt eine klare Trennung der Verantwortlichkeiten mit:

1. **51 Interfaces** die die Geschäftskonzepte definieren
2. **Starke Typisierung** durch TypedObjectId<T> Pattern
3. **Klare Modul-Grenzen** zwischen verschiedenen Geschäftsbereichen
4. **Connector-Pattern** für externe System-Integration
5. **Hierarchische Strukturen** für Projekte, Teams und Kostenstellen

Die Architektur folgt Domain-Driven Design Prinzipien mit klaren Bounded Contexts und Interface-basierter Abstraktion für maximale Flexibilität und Austauschbarkeit.