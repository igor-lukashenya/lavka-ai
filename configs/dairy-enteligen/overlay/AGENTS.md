# Dairy Enteligen

## Launch Model
- Run Pi from this project root so sessions and `/resume` stay scoped to Dairy Enteligen.

## Deep Project Context
- Read `.pi/cr3w/context.md` for deeper project architecture and domain context.
- Read `.pi/cr3w/workspace.yaml` for repo names and workspace mappings.

## Project Info
- Customer: Cargill
- Jira: https://cargill.atlassian.net (project key: DE)
- Task management: Azure DevOps
- Description: Dairy analytics platform

## Repos In This Folder
- dairy-enteligen-api - .NET and Azure backend
- dairy-enteligen-ui - React, TypeScript, and Vite frontend

## Architecture
- Backend pattern: CQRS via CDS-CQRS
- Frontend pattern: React and TypeScript with Vite
- Testing: xUnit for backend, Vitest for frontend
- Database: Azure SQL

## Conventions
- Check CDS shared libraries before creating new helpers.
- This UI is React based and should not be treated like the older Angular setups.
