# Brewery Management System

## Overview
Core product for brewery operations management (Angry Armada).

## Tech Stack
- **Backend**: .NET 9.0 / C# / ASP.NET Core Web API, MediatR, FluentValidation, AutoMapper, Gridify/Sieve
- **Frontend**: React 19 + TypeScript (Vite), Blazor WebAssembly (MudBlazor), Electron Desktop (Ant Design)
- **Infrastructure**: Docker + Docker Compose, GitHub Actions CI/CD
- **Database**: PostgreSQL, Entity Framework Core 9 (Code First, Npgsql)
- **Architecture**: CQRS (custom Armada.CQRS library), Clean/Layered Architecture, Unit of Work (URF)
- **Auth**: JWT Bearer (Supabase), Google OAuth 2.0, ASP.NET Core Identity
- **Testing**: xUnit, Moq, FluentAssertions, Bogus, Playwright (E2E), Coverlet

## Key Patterns
- **Solution structure**: server/ (API + Application + Infrastructure + Persistence + URF), shared/ (Domain + DTOs + Constants + CQRS + FPS), client-react/, client-blazor/, client-desktop/, e2e/
- CQRS with Command/Query/Notification dispatchers and middleware pipeline
- Soft Deletes (ISoftDeleted), Audit Fields (ICreateDateAudited, IModifyDateAudited)
- Multi-tenant (Tenants entity)
- 19+ REST controllers, 70+ EF Core migrations
- CI/CD: GitHub Actions on PR to main

## Active Initiatives
-
