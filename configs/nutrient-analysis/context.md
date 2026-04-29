# Nutrient Analysis

## Overview
Lab sample management platform with NIR (Near-Infrared) integration for Cargill.
Handles sample creation, analysis workflows, and instrument data upload.

## Tech Stack
- **Backend**: .NET / C# with Azure (App Services, Azure Search)
- **Frontend**: Angular / TypeScript
- **Desktop Integration**: .NET MSIX packages for Windows integration services
- **Database**: Azure SQL, Azure Search
- **Shared Libraries**: CDS-CQRS, CDS-URF, CDS-AzureSearchClient, CDS-UI-Library

## Key Patterns
- All APIs follow CQRS pattern via CDS-CQRS
- UI shares components from CDS-UI-Library — check there before creating new components
- Windows integration services are packaged as MSIX for distribution
- Database connections use DigiCert Global Root G2 certificates (per environment)
- Multiple environments: Dev, Test, Stage, Prod

## Key Relationships
- **NAIntegrations** is the Windows desktop bridge between lab instruments and the API
- **CDS-UI-Library** provides shared Angular components
- **CDS-CQRS** and **CDS-URF** provide backend patterns

## Active Initiatives
-

## Notes
- Excalidraw diagrams exist at the workspace root for integration architecture
