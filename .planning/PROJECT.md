# Belegerfassung (Barbuda Invoice Management — Reimplementation)

## What This Is

A standalone web application for capturing, managing, verifying, and releasing incoming
invoices ("Belege"). Belegerfasser upload PDF invoices, mark positions visually on a PDF
preview, assign them to project tasks / cost units / cost centers / booking accounts / verifiers,
route them through a multi-stage four-eyes approval workflow, and export approved invoices as a
Sage-compatible CSV for ERP import. It is a ground-up rebuild of the existing Barbuda
.NET/AngularJS invoice module on a modern Java/Spring + React + PostgreSQL stack. The legacy
system is a **functional reference only** — no code migration, no data migration.

## Core Value

An invoice can be captured from a PDF, split and assigned to the right project/account/verifier,
approved through the four-eyes workflow, and exported correctly for the ERP. If that end-to-end
flow works reliably and produces correct bookings, everything else is secondary.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. -->

(None yet — ship to validate)

### Active

<!-- Current scope. Building toward these. Hypotheses until shipped. -->

- [ ] PDF invoice capture: scan inbox directory on demand, preview PDF, create invoice record, archive the PDF/PNG by year/month
- [ ] PDF→PNG conversion for the invoice preview image
- [ ] Visual position marking on the preview (Y-coordinate strips: YStart/YEnd)
- [ ] Invoice header data: invoice number, internal reference number, dates, gross/net, currency + exchange rate, creditor, invoice type (Debit/Credit), text
- [ ] Positions with debit/credit accounts, tax rate + tax code, booking text, assigned verifier
- [ ] Subpositions splitting a position across project tasks / cost units / cost centers
- [ ] Multi-stage verification workflow (four-eyes): per-position verifier assignment, mark-verified, derived invoice lifecycle states
- [ ] Duplicate detection (by invoice number + date, and by amount + creditor) as a non-blocking warning
- [ ] Reference number generation (format "YYYY-MM NNNNN")
- [ ] Sage-compatible tab-separated CSV export of approved invoices (with tax type VS/VH/US/UH, rounding compensation, currency conversion)
- [ ] Cancellation (Storno) bookings with account toggling, type inversion, "S" reference suffix, and predecessor chaining; new-from-cancellation correction flow
- [ ] Soft delete of invoices (IsDeleted) and closed state (IsClosed) handling
- [ ] Search/filter invoices (closed/open, year, month, free text, by verifier)
- [ ] Verifier views: see only invoices/positions assigned to me; mark my positions verified
- [ ] Email notifications to verifiers for open positions (scheduled job)
- [ ] Authentication & role-based authorization: Erfasser, Prüfer, Admin (Spring Security + DB-stored users/roles)

### Out of Scope

<!-- Explicit boundaries with reasoning. -->

- Flowers external-API subsystem (FlowersInvoice/FlowersInvoiceItem ingestion) — decoupled from the core, deferred to a later milestone (v2)
- Data migration from the legacy Barbuda database — explicitly a fresh build, no migration
- Code/architecture migration from .NET/AngularJS — legacy is a functional reference only
- Direct Sage database access (SageInvoiceExportConnector writing to Sage tables) — v1 uses CSV export + manual import only
- Sage document back-linking (CreateDocuments / DocumentService links into Sage) — depends on direct Sage integration, deferred with the rest of Sage coupling

## Context

- **Domain reference:** Full requirements live in `docs/BELEG_ANALYSIS.md` (architecture + features)
  and `docs/BARBUDA_CORE_DOMAIN.md` (complete domain model: entities, interfaces, relationships).
  `SPEC.md` is the reimplementation brief; `Project-Setup-Features.md` records setup decisions.
- **Legacy stack (reference only):** .NET Framework 4.8, ASP.NET MVC, AngularJS 1.4, NHibernate,
  Spring.NET, SQL Server. Used to understand behavior, not to copy code.
- **Devcontainer already built:** compose-based, service `app`, Java 21 + Maven 3.9.9 (`mvnw`,
  never Gradle), Node 22 via fnm (React/Vite), PostgreSQL 16 service, Mailpit SMTP test server
  (ports 8080 app, 5173 vite, 5432 db, 8025 mailpit UI, 1025 SMTP). `post-create.sh` loads
  Maven/npm deps only once `backend/` and `frontend/` skeletons exist (currently guarded).
- **Domain shape:** Invoice (root) → InvoicePosition (accounts, tax, verifier, Y-coords) →
  InvoiceSubposition (project task / cost unit / cost center split). Invoices chain via
  Predecessor for cancellations. Lifecycle is modeled by boolean flags
  (IsClosed/IsDeleted/IsCancellation/IsScan + per-position IsVerified), not a single status enum.
- **Known data-integrity note from legacy:** a Position should have ≥1 Subposition (CSV export
  iterates subpositions), but the legacy system did not enforce this with constraints — the new
  build should consider enforcing it.
- **Maven mirror caveat:** the mounted host `~/.m2` may contain a Queo-Nexus mirror; this repo
  may need to be pointed at Maven Central.

## Constraints

- **Tech stack**: Java 21 + Spring Boot, Maven (`mvnw`, never Gradle) — required by client + setup rules
- **Frontend**: React (Node 22, Vite) — required by client
- **Persistence**: PostgreSQL 16 — confirmed in setup review (chosen over MariaDB/SQL Server); the entire devcontainer is wired for it. Use Decimal types for monetary values (accounting correctness).
- **Migrations**: versioned schema migrations (Flyway) per setup features
- **Email (dev)**: Mailpit SMTP test server is provided in the devcontainer for verifier notifications
- **Accounting correctness**: monetary amounts, tax computation, and rounding compensation (max 1 cent/position) must match documented Sage CSV behavior

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| PostgreSQL 16 (not MariaDB from the command) | Setup review chose Postgres for strict constraints + decimal accounting; devcontainer already fully wired for it; reworking to MariaDB would be pure infra churn | — Pending |
| Flowers subsystem out of v1 | Decoupled from core, no mapping to legacy invoices; core invoice flow delivers the value | — Pending |
| Sage-compatible CSV export (no direct Sage DB) | Matches documented real workflow (download CSV → manual import); avoids coupling to a Sage DB in v1 | — Pending |
| Spring Security + DB-stored users/roles | Standalone greenfield app; reproduces Erfasser/Prüfer/Admin role model without an external IdP dependency | — Pending |
| Java 21 + Spring Boot + Maven, React + Vite | Client stack mandate + setup rules (Maven, not Gradle) | — Pending |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-06-16 after initialization*
