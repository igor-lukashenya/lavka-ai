# Customer Context: Angry Armada

## Overview
Angry Armada - brewery management system project.

## Tech Stack
- **Backend**: .NET 9.0 / C# / ASP.NET Core Web API, MediatR, FluentValidation, AutoMapper, Gridify/Sieve
- **Frontend**: React 19 + TypeScript (Vite), Blazor WebAssembly (MudBlazor), Electron Desktop (Ant Design)
- **Infrastructure**: Docker + Docker Compose, GitHub Actions CI/CD
- **Database**: PostgreSQL, Entity Framework Core 9 (Code First, Npgsql)
- **Architecture**: CQRS (custom Armada.CQRS library), Clean/Layered Architecture, Unit of Work (URF)
- **Auth**: JWT Bearer (Supabase), Google OAuth 2.0, ASP.NET Core Identity
- **Testing**: xUnit, Moq, FluentAssertions, Bogus, Playwright (E2E), Coverlet

## Key Relationships
- **cqrs** - shared CQRS library/pattern used by the main project
- **authentication-examples** - reference implementations for auth

## Important Context for Agents
- **Solution structure**: server/ (API + Application + Infrastructure + Persistence + URF), shared/ (Domain + DTOs + Constants + CQRS + FPS), client-react/, client-blazor/, client-desktop/, e2e/
- **Patterns**: CQRS with Command/Query/Notification dispatchers and middleware pipeline, Soft Deletes (ISoftDeleted), Audit Fields (ICreateDateAudited, IModifyDateAudited), Multi-tenant (Tenants entity)
- **19+ REST controllers**: Recipes, Warehouses, Quantities, Purchases, ProductionCycles, Suppliers, Entities, CustomAttributes, Tenants, etc.
- **70+ EF Core migrations** - significant schema evolution
- **CI/CD**: GitHub Actions on PR to main (.cs/.csproj changes) - restore -> build -> test

## Active Initiatives
-

## Notes
-
