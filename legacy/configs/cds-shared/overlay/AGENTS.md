# CDS - Core Data Services

## Launch Model
- Run Pi from this project root so sessions and `/resume` stay scoped to CDS.

## Deep Project Context
- Read `.pi/cr3w/context.md` for deeper project architecture and domain context.
- Read `.pi/cr3w/workspace.yaml` for repo names and workspace mappings.

## Project Info
- Customer: Cargill
- Jira: https://cargill.atlassian.net (project key: CDS)
- Description: Shared libraries and infrastructure used by other Cargill projects

## Repos In This Folder
- CDS-CQRS - CQRS library
- CDS-URF - Unit of Work library
- CDS-AzureSearchClient - Azure Search wrapper
- CDS-UI-Library - Angular shared UI library
- CDS-FPS - Shared backend utilities
- CDS-FD-APIM-Premium - Azure infrastructure templates
- CDS-Shared-FrontDoor-Premium - shared Front Door templates

## Architecture
- Backend pattern: shared .NET libraries
- Frontend pattern: Angular library development
- Testing: xUnit
- Infrastructure: Azure Bicep

## Conventions
- Changes here can affect multiple downstream projects.
- Favor backward compatibility when updating shared libraries.
- Treat infrastructure repo changes as high-risk.
