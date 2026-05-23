# Customer Context: Cargill

## Overview
Cargill is a large agricultural and food production company. We develop multiple software platforms
for their operations including commodity trading (Galleon), laboratory nutrient analysis,
core sample management (Unity), and dairy analytics.

## Tech Stack
- **Backend**: .NET / C# with Azure (App Services, Azure Search, Front Door, APIM)
- **Frontend**: Angular / TypeScript
- **Shared Libraries**: CDS-* packages (CQRS, URF, Azure Search Client, UI Library)
- **Infrastructure**: Azure Bicep, Front Door Premium, APIM Premium
- **Desktop Integration**: .NET MSIX packages for Windows integration services
- **Databases**: Azure SQL, Azure Search

## Key Relationships
- **CDS-UI-Library** is the shared Angular component library used by all frontend apps
- **CDS-CQRS** and **CDS-URF** are shared backend patterns used across APIs
- **CDS-AzureSearchClient** wraps Azure Search for all services
- **CDS-FD-APIM-Premium** and **CDS-Shared-FrontDoor-Premium** are shared infrastructure (Bicep)
- **NAIntegrations** is the Windows desktop bridge between lab instruments and Nutrient-Analysis-API

## Important Context for Agents
- All APIs follow CQRS pattern via CDS-CQRS
- UI apps share components from CDS-UI-Library - check there before creating new components
- Infrastructure uses Azure Bicep templates, deployed via Azure DevOps pipelines
- Windows integration services are packaged as MSIX for distribution
- Database connections use DigiCert Global Root G2 certificates (per environment)

## Active Initiatives
<!-- Update this section as projects evolve -->
-

## Notes
- Excalidraw diagrams exist at the workspace root for integration architecture
- Multiple environment configs: Dev, Test, Stage, Prod (matching cert files)
