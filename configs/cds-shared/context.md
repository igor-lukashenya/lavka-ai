# CDS Shared Libraries

## Overview
Core data services and shared libraries used across all Cargill projects.
These provide common patterns, UI components, and infrastructure templates.

## Libraries
- **CDS-CQRS** — CQRS pattern (Command/Query separation) used by all APIs
- **CDS-URF** — Unit of Work pattern for data access
- **CDS-AzureSearchClient** — Azure Search wrapper for all services
- **CDS-UI-Library** — Shared Angular component library for all frontends
- **CDS-FPS** — Shared backend utilities
- **CDS-FD-APIM-Premium** — Azure Front Door + APIM infrastructure (Bicep)
- **CDS-Shared-FrontDoor-Premium** — Shared Front Door Premium infrastructure (Bicep)

## Key Patterns
- Check CDS-UI-Library before creating new UI components
- All APIs must use CDS-CQRS for command/query handling
- Infrastructure uses Azure Bicep templates, deployed via Azure DevOps

## Used By
- nutrient-analysis, galleon, unity, dairy-enteligen, na-integrations
