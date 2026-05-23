# Galleon

## Launch Model
- Run Pi from this project root so sessions and `/resume` stay scoped to Galleon.

## Deep Project Context
- Read `.pi/cr3w/context.md` for deeper project architecture and domain context.
- Read `.pi/cr3w/workspace.yaml` for repo names and workspace mappings.

## Project Info
- Customer: Cargill
- Jira: https://cargill.atlassian.net (project key: GAL)
- Description: Commodity trading platform

## Repos In This Folder
- Galleon-API - .NET and Azure backend
- Galleon-UI - React and TypeScript frontend

## Architecture
- Backend pattern: CQRS via CDS-CQRS
- Frontend pattern: React and TypeScript
- Testing: xUnit
- Database: Azure SQL
- Infrastructure: Azure Bicep, Front Door, APIM

## Conventions
- Check CDS shared libraries before creating new helpers.
- Shared Angular components from CDS-UI-Library are still in use in some areas.
