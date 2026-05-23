# Nutrient Analysis

## Launch Model
- Run Pi from this project root so sessions and `/resume` stay scoped to Nutrient Analysis.

## Deep Project Context
- Read `.pi/cr3w/context.md` for deeper project architecture and domain context.
- Read `.pi/cr3w/workspace.yaml` for repo names and workspace mappings.

## Project Info
- Customer: Cargill
- Jira: https://cargill.atlassian.net (project key: NA)
- Environments: Dev, Test, Stage, Prod

## Repos In This Folder
- Nutrient-Analysis-API - .NET 8 backend API
- Nutrient-Analysis-UI - React and TypeScript frontend
- Nutrient-Analysis-NIR-Uploader - .NET desktop bridge
- Nutrient-Analysis-Windows-Integration - .NET MSIX integration service

## Architecture
- Backend pattern: CQRS via CDS-CQRS
- Frontend pattern: React and TypeScript
- Testing: xUnit
- Database: Azure SQL and Azure Search

## Conventions
- Check CDS shared libraries before creating new helpers.
- NAIntegrations is the Windows desktop bridge between lab instruments and the API.
- Windows integration services are packaged as MSIX for distribution.
