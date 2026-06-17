# Barbuda Domain Model - Vollständiges Klassendiagramm

## Übersicht

Dieses Dokument enthält ein umfassendes Klassendiagramm aller Domain-Klassen aus allen Modulen der Barbuda-Anwendung. Die Module sind als Packages dargestellt, mit allen Beziehungen zwischen den Klassen.

## Klassendiagramm

```mermaid
classDiagram
    %% ==========================================
    %% Package: Barbuda.Core
    %% ==========================================
    
    namespace Core {
        class `Core::Entity`
        class `Core::User`
        class `Core::Role`
        class `Core::Permission`
        class `Core::UserToRoleAssociation`
        class `Core::Calendar`
        class `Core::CalendarItem`
        class `Core::PlanningItem`
        class `Core::Projectplan`
        class `Core::ProjectplanTask`
        class `Core::Dependency`
        class `Core::Invoice`
        class `Core::InvoicePosition`
        class `Core::InvoiceSubposition`
        class `Core::Document`
        class `Core::WorkingTimeAccountEntry`
        class `Core::Message`
        class `Core::SystemInformation`
        class `Core::FlowersInvoice`
        class `Core::FlowersInvoiceItem`
        class `Core::ThirdPartyCostItem`
        class `Core::TicketServer`
        class `Core::TicketServerUserCredentials`
        class `Core::TicketProject`
        class `Core::Ticket`
        class `Core::LogEntry`
        class `Core::SystemRequest`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Core.Resource
    %% ==========================================
    
    namespace CoreResource {
        class `CoreResource::Resource`
        class `CoreResource::Team`
        class `CoreResource::Department`
        class `CoreResource::Unit`
        class `CoreResource::ResourceType`
        class `CoreResource::GenericTeamResource`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Core.Absence
    %% ==========================================
    
    namespace CoreAbsence {
        class `CoreAbsence::Absence`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Core.TeamResource
    %% ==========================================
    
    namespace CoreTeamResource {
        class `CoreTeamResource::TeamResource`
        class `CoreTeamResource::AssociatedResource`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Core.ProjectOnly
    %% ==========================================
    
    namespace CoreProjectOnly {
        class `CoreProjectOnly::Project`
        class `CoreProjectOnly::ProjectTask`
        class `CoreProjectOnly::RecordedTime`
        class `CoreProjectOnly::ProjectType`
        class `CoreProjectOnly::ProjectTaskType`
        class `CoreProjectOnly::BudgetGroup`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Sage.Absence
    %% ==========================================
    
    namespace SageAbsence {
        class `SageAbsence::Absence`
        class `SageAbsence::AbsenceId`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Sage.BusinessPartner
    %% ==========================================
    
    namespace SageBusinessPartner {
        class `SageBusinessPartner::BusinessPartner`
        class `SageBusinessPartner::ContactPerson`
        class `SageBusinessPartner::Customer`
        class `SageBusinessPartner::Supplier`
        class `SageBusinessPartner::GeneralLedgerAccount`
        class `SageBusinessPartner::CostUnit`
        class `SageBusinessPartner::CostCenter`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Sage.ProjectInvoicing
    %% ==========================================
    
    namespace SageProjectInvoicing {
        class `SageProjectInvoicing::SanBsMessage`
        class `SageProjectInvoicing::SanBsDocument`
        class `SageProjectInvoicing::SanBsDocumentPosition`
        class `SageProjectInvoicing::ArticleMapping`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.Jira.Issue
    %% ==========================================
    
    namespace JiraIssue {
        class `JiraIssue::JiraProject`
        class `JiraIssue::Issue`
        class `JiraIssue::JiraSprint`
        class `JiraIssue::JiraUserCredentials`
    }

    %% ==========================================
    %% Package: Barbuda.Connector.SAP.Absence
    %% ==========================================
    
    namespace SAPAbsence {
        class `SAPAbsence::Absence`
    }

    %% ==========================================
    %% Beziehungen innerhalb Core
    %% ==========================================
    
    `Core::Entity` <|-- `Core::User` : inherits
    `Core::Entity` <|-- `Core::Calendar` : inherits
    `Core::Entity` <|-- `Core::PlanningItem` : inherits
    `Core::Entity` <|-- `Core::Projectplan` : inherits
    `Core::Entity` <|-- `Core::Invoice` : inherits
    `Core::Entity` <|-- `Core::Document` : inherits
    `Core::Entity` <|-- `Core::WorkingTimeAccountEntry` : inherits
    
    `Core::User` "1" --> "*" `Core::UserToRoleAssociation` : has
    `Core::Role` "1" --> "*" `Core::UserToRoleAssociation` : has
    `Core::Role` "1" --> "*" `Core::Permission` : contains
    
    `Core::Calendar` "1" --> "*" `Core::CalendarItem` : contains
    
    `Core::PlanningItem` "*" --> "0..1" `CoreResource::Resource` : ResourceId
    `Core::PlanningItem` "*" --> "0..1" `CoreProjectOnly::Project` : ProjectId
    `Core::PlanningItem` "*" --> "0..1" `CoreProjectOnly::ProjectTask` : ProjectTaskId
    `Core::PlanningItem` "*" --> "0..1" `CoreResource::Resource` : CreatorId
    
    `Core::Projectplan` "*" --> "0..1" `CoreProjectOnly::Project` : ProjectId
    `Core::Projectplan` "*" --> "0..1" `CoreResource::Resource` : CreatorId
    `Core::Projectplan` "1" --> "*" `Core::ProjectplanTask` : contains
    
    `Core::ProjectplanTask` "*" --> "0..1" `Core::ProjectplanTask` : ParentTaskId
    `Core::ProjectplanTask` "*" --> "*" `CoreResource::Resource` : ResourceIds
    `Core::ProjectplanTask` "1" --> "*" `Core::Dependency` : has
    
    `Core::Invoice` "*" --> "0..1" `CoreResource::Resource` : CreatorId
    `Core::Invoice` "1" --> "*" `Core::InvoicePosition` : contains
    `Core::Invoice` "0..1" --> "0..1" `Core::Invoice` : Predecessor
    
    `Core::InvoicePosition` "1" --> "*" `Core::InvoiceSubposition` : contains
    
    `Core::WorkingTimeAccountEntry` "*" --> "0..1" `CoreResource::Resource` : ResourceId
    `Core::WorkingTimeAccountEntry` "*" --> "0..1" `CoreAbsence::Absence` : AbsenceId
    
    `Core::Message` "*" --> "0..1" `CoreResource::Resource` : RecipientId
    
    `Core::FlowersInvoice` "1" --> "*" `Core::FlowersInvoiceItem` : contains
    
    `Core::TicketServer` "1" --> "*" `Core::TicketProject` : hosts
    `Core::TicketServer` "1" --> "*" `Core::TicketServerUserCredentials` : has
    `Core::TicketServerUserCredentials` "*" --> "1" `Core::User` : for
    `Core::TicketProject` "1" --> "*" `Core::Ticket` : contains
    
    `Core::CalendarItem` "*" --> "0..1" `CoreResource::Resource` : ResourceId
    
    %% ==========================================
    %% Beziehungen Core.Resource
    %% ==========================================
    
    `CoreResource::Resource` "*" --> "0..1" `CoreResource::Team` : belongs to
    `CoreResource::Resource` "*" --> "0..1" `CoreResource::Department` : belongs to
    `CoreResource::Resource` "*" --> "0..1" `CoreResource::ResourceType` : has type
    
    `CoreResource::Team` "*" --> "0..1" `CoreResource::Unit` : belongs to
    
    `CoreResource::GenericTeamResource` "*" --> "0..1" `CoreResource::Team` : represents
    
    %% ==========================================
    %% Beziehungen Core.Absence
    %% ==========================================
    
    `CoreAbsence::Absence` "*" --> "1" `CoreResource::Resource` : ResourceId
    
    %% ==========================================
    %% Beziehungen Core.TeamResource
    %% ==========================================
    
    `CoreTeamResource::TeamResource` "1" --> "*" `CoreTeamResource::AssociatedResource` : contains
    `CoreTeamResource::TeamResource` "*" --> "0..1" `CoreResource::Department` : belongs to
    `CoreTeamResource::TeamResource` "*" --> "0..1" `CoreResource::ResourceType` : has type
    
    `CoreTeamResource::AssociatedResource` "*" --> "0..1" `CoreResource::Team` : belongs to
    `CoreTeamResource::AssociatedResource` "*" --> "0..1" `CoreResource::ResourceType` : has type
    
    %% ==========================================
    %% Beziehungen Core.ProjectOnly
    %% ==========================================
    
    `CoreProjectOnly::Project` "*" --> "0..1" `CoreProjectOnly::ProjectType` : has type
    `CoreProjectOnly::Project` "*" --> "0..1" `CoreProjectOnly::BudgetGroup` : belongs to
    `CoreProjectOnly::Project` "*" --> "0..1" `SageBusinessPartner::BusinessPartner` : BusinessPartnerId
    `CoreProjectOnly::Project` "*" --> "0..1" `CoreResource::Resource` : ProjectManagerId
    `CoreProjectOnly::Project` "*" --> "0..1" `SageBusinessPartner::ContactPerson` : ProjectContactId
    
    `CoreProjectOnly::ProjectTask` "*" --> "1" `CoreProjectOnly::Project` : belongs to
    `CoreProjectOnly::ProjectTask` "*" --> "0..1" `CoreProjectOnly::ProjectTaskType` : has type
    `CoreProjectOnly::ProjectTask` "*" --> "0..1" `CoreProjectOnly::ProjectTask` : ParentTask
    `CoreProjectOnly::ProjectTask` "*" --> "*" `CoreResource::Resource` : ExplicitTimeTrackingResourceIds
    
    `CoreProjectOnly::RecordedTime` "*" --> "1" `CoreProjectOnly::Project` : on project
    `CoreProjectOnly::RecordedTime` "*" --> "0..1" `CoreProjectOnly::ProjectTask` : on task
    `CoreProjectOnly::RecordedTime` "*" --> "1" `CoreResource::Resource` : ResourceId
    
    %% ==========================================
    %% Beziehungen Sage.Absence
    %% ==========================================
    
    `SageAbsence::Absence` "1" --> "1" `SageAbsence::AbsenceId` : has key
    `SageAbsence::Absence` "*" --> "1" `CoreResource::Resource` : ResourceId
    
    %% ==========================================
    %% Beziehungen Sage.BusinessPartner
    %% ==========================================
    
    `SageBusinessPartner::BusinessPartner` "1" --> "*" `SageBusinessPartner::ContactPerson` : has contacts
    `SageBusinessPartner::BusinessPartner` "*" --> "0..1" `SageBusinessPartner::ContactPerson` : PrimaryContact
    
    `SageBusinessPartner::Customer` "1" --> "1" `SageBusinessPartner::BusinessPartner` : references
    `SageBusinessPartner::Supplier` "1" --> "1" `SageBusinessPartner::BusinessPartner` : references
    
    `SageBusinessPartner::ContactPerson` "*" --> "1" `SageBusinessPartner::BusinessPartner` : belongs to
    
    `SageBusinessPartner::CostCenter` "1" --> "*" `SageBusinessPartner::CostCenter` : sub-centers
    
    %% ==========================================
    %% Beziehungen Sage.ProjectInvoicing
    %% ==========================================
    
    `SageProjectInvoicing::SanBsMessage` "1" --> "1" `SageProjectInvoicing::SanBsDocument` : has document
    `SageProjectInvoicing::SanBsDocument` "1" --> "*" `SageProjectInvoicing::SanBsDocumentPosition` : has positions
    `SageProjectInvoicing::SanBsDocument` "*" --> "0..1" `CoreProjectOnly::Project` : BarbudaProjectId
    `SageProjectInvoicing::SanBsDocumentPosition` "*" --> "0..1" `CoreProjectOnly::ProjectTask` : BarbudaProjectTaskId
    
    %% ==========================================
    %% Beziehungen Jira.Issue
    %% ==========================================
    
    `JiraIssue::JiraUserCredentials` "*" --> "1" `Core::User` : for user
    
    %% ==========================================
    %% Beziehungen SAP.Absence
    %% ==========================================
    
    `SAPAbsence::Absence` "*" --> "1" `CoreResource::Resource` : ResourceId
```

## Legende

### Package-Struktur
- **Core**: Zentrale Domain-Modelle und Geschäftslogik
- **CoreResource**: Interne Ressourcenverwaltung (Mitarbeiter, Teams, Abteilungen)
- **CoreAbsence**: Interne Abwesenheitsverwaltung
- **CoreTeamResource**: Legacy Team-basierte Ressourcenverwaltung
- **CoreProjectOnly**: Vereinfachte Projektverwaltung
- **SageAbsence**: Sage ERP Abwesenheitsintegration
- **SageBusinessPartner**: Sage ERP Geschäftspartner-Integration
- **SageProjectInvoicing**: Sage ERP Projektabrechnung
- **JiraIssue**: JIRA Issue-Tracking Integration
- **SAPAbsence**: SAP HR Abwesenheitsintegration

### Beziehungstypen
- `<|--` : Vererbung (inherits)
- `-->` : Assoziation/Referenz
- `"1"` : Kardinalität Eins
- `"*"` : Kardinalität Viele
- `"0..1"` : Kardinalität Optional

### Wichtige Cross-Module Beziehungen

1. **Core → CoreResource**: 
   - PlanningItem, Projectplan, Invoice, Message, etc. referenzieren Resource
   
2. **Core → CoreProjectOnly**:
   - PlanningItem referenziert Project und ProjectTask
   - Projectplan referenziert Project
   
3. **CoreProjectOnly → SageBusinessPartner**:
   - Project referenziert BusinessPartner und ContactPerson
   
4. **SageProjectInvoicing → CoreProjectOnly**:
   - SanBsDocument referenziert Project
   - SanBsDocumentPosition referenziert ProjectTask
   
5. **Alle Absence-Module → CoreResource**:
   - Alle Absence-Implementierungen referenzieren Resource

## Architektur-Merkmale

### Connector-Pattern
Jedes externe System wird durch einen eigenen Connector mit eigenen Domain-Modellen integriert:
- Sage-Connectors für ERP-Integration
- JIRA-Connector für Issue-Tracking
- SAP-Connector für HR-Integration

### Interface-basierte Abstraktion
Viele Klassen implementieren Interfaces (IResource, IProject, IAbsence, etc.), was Austauschbarkeit und Testbarkeit ermöglicht.

### Domain-Driven Design
Klare Bounded Contexts mit definierten Aggregaten und Value Objects pro Modul.

### TypedObjectId Pattern
Typsichere Referenzen zwischen Aggregaten über Module hinweg.