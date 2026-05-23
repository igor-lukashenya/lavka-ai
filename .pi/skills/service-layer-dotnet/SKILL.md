---
name: service-layer-dotnet
description: Implementation patterns for .NET Service Layer architecture. Use when implementing backend features in projects that use traditional services/repositories without CQRS.
---

# Service Layer .NET Implementation Pattern

## When to Use

Load this skill when the project's architecture specifies `pattern: service-layer` or does NOT use CDS-CQRS.

## Folder Structure

```
src/
├── Controllers/
│   └── {Feature}Controller.cs
├── Services/
│   ├── Interfaces/
│   │   └── I{Feature}Service.cs       # Service contract
│   └── {Feature}Service.cs            # Business logic
├── Repositories/
│   ├── Interfaces/
│   │   └── I{Feature}Repository.cs    # Data access contract
│   └── {Feature}Repository.cs         # Data access implementation
├── Models/
│   ├── Entities/
│   │   └── {Entity}.cs
│   ├── DTOs/
│   │   ├── {Feature}Request.cs
│   │   └── {Feature}Response.cs
│   └── Mappings/
│       └── {Feature}Profile.cs        # AutoMapper profile
├── Data/
│   ├── AppDbContext.cs
│   └── Configurations/
│       └── {Entity}Configuration.cs
├── Validators/
│   └── {Feature}RequestValidator.cs   # FluentValidation (optional)
└── Extensions/
    └── ServiceCollectionExtensions.cs
```

## Service Interface Pattern

```csharp
// Services/Interfaces/I{Feature}Service.cs
public interface I{Feature}Service
{
    Task<{Feature}Response> GetByIdAsync(int id, CancellationToken ct = default);
    Task<PagedResult<{Feature}Response>> GetListAsync({Feature}FilterRequest filter, CancellationToken ct = default);
    Task<{Feature}Response> CreateAsync({Feature}CreateRequest request, CancellationToken ct = default);
    Task<{Feature}Response> UpdateAsync(int id, {Feature}UpdateRequest request, CancellationToken ct = default);
    Task DeleteAsync(int id, CancellationToken ct = default);
}
```

## Service Implementation Pattern

```csharp
// Services/{Feature}Service.cs
public class {Feature}Service : I{Feature}Service
{
    private readonly I{Feature}Repository _repository;
    private readonly IMapper _mapper;
    private readonly ILogger<{Feature}Service> _logger;

    public {Feature}Service(
        I{Feature}Repository repository,
        IMapper mapper,
        ILogger<{Feature}Service> logger)
    {
        _repository = repository;
        _mapper = mapper;
        _logger = logger;
    }

    public async Task<{Feature}Response> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var entity = await _repository.GetByIdAsync(id, ct)
            ?? throw new NotFoundException($"{nameof({Entity})} with id {id} not found");
        return _mapper.Map<{Feature}Response>(entity);
    }

    public async Task<{Feature}Response> CreateAsync({Feature}CreateRequest request, CancellationToken ct = default)
    {
        var entity = _mapper.Map<{Entity}>(request);
        await _repository.AddAsync(entity, ct);
        await _repository.SaveChangesAsync(ct);
        _logger.LogInformation("Created {Feature} with id {Id}", entity.Id);
        return _mapper.Map<{Feature}Response>(entity);
    }

    public async Task<{Feature}Response> UpdateAsync(int id, {Feature}UpdateRequest request, CancellationToken ct = default)
    {
        var entity = await _repository.GetByIdAsync(id, ct)
            ?? throw new NotFoundException($"{nameof({Entity})} with id {id} not found");
        _mapper.Map(request, entity);
        _repository.Update(entity);
        await _repository.SaveChangesAsync(ct);
        return _mapper.Map<{Feature}Response>(entity);
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var entity = await _repository.GetByIdAsync(id, ct)
            ?? throw new NotFoundException($"{nameof({Entity})} with id {id} not found");
        _repository.Remove(entity);
        await _repository.SaveChangesAsync(ct);
    }
}
```

## Repository Pattern

```csharp
// Repositories/Interfaces/I{Feature}Repository.cs
public interface I{Feature}Repository
{
    Task<{Entity}?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<IReadOnlyList<{Entity}>> GetAllAsync(CancellationToken ct = default);
    Task<PagedResult<{Entity}>> GetPagedAsync(int page, int size, CancellationToken ct = default);
    Task AddAsync({Entity} entity, CancellationToken ct = default);
    void Update({Entity} entity);
    void Remove({Entity} entity);
    Task SaveChangesAsync(CancellationToken ct = default);
}

// Repositories/{Feature}Repository.cs
public class {Feature}Repository : I{Feature}Repository
{
    private readonly AppDbContext _context;

    public {Feature}Repository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<{Entity}?> GetByIdAsync(int id, CancellationToken ct = default)
        => await _context.Set<{Entity}>().FindAsync(new object[] { id }, ct);

    public async Task AddAsync({Entity} entity, CancellationToken ct = default)
        => await _context.Set<{Entity}>().AddAsync(entity, ct);

    public void Update({Entity} entity)
        => _context.Set<{Entity}>().Update(entity);

    public void Remove({Entity} entity)
        => _context.Set<{Entity}>().Remove(entity);

    public async Task SaveChangesAsync(CancellationToken ct = default)
        => await _context.SaveChangesAsync(ct);
}
```

## Controller Pattern

```csharp
[ApiController]
[Route("api/v{version:apiVersion}/[controller]")]
[ApiVersion("1.0")]
[Authorize]
public class {Feature}Controller : ControllerBase
{
    private readonly I{Feature}Service _service;

    public {Feature}Controller(I{Feature}Service service)
    {
        _service = service;
    }

    [HttpGet("{id}")]
    [ProducesResponseType(typeof({Feature}Response), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _service.GetByIdAsync(id, ct);
        return Ok(result);
    }

    [HttpPost]
    [ProducesResponseType(typeof({Feature}Response), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Create([FromBody] {Feature}CreateRequest request, CancellationToken ct)
    {
        var result = await _service.CreateAsync(request, ct);
        return CreatedAtAction(nameof(GetById), new { id = result.Id }, result);
    }

    [HttpPut("{id}")]
    [ProducesResponseType(typeof({Feature}Response), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] {Feature}UpdateRequest request, CancellationToken ct)
    {
        var result = await _service.UpdateAsync(id, request, ct);
        return Ok(result);
    }

    [HttpDelete("{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        await _service.DeleteAsync(id, ct);
        return NoContent();
    }
}
```

## DI Registration

```csharp
// Extensions/ServiceCollectionExtensions.cs
public static class ServiceCollectionExtensions
{
    public static IServiceCollection Add{Feature}Services(this IServiceCollection services)
    {
        services.AddScoped<I{Feature}Service, {Feature}Service>();
        services.AddScoped<I{Feature}Repository, {Feature}Repository>();
        return services;
    }
}
```

## Key Rules

1. **Controllers are thin** - only HTTP concerns (routing, status codes, model binding)
2. **Services contain business logic** - validation, orchestration, domain rules
3. **Repositories handle data access** - EF Core operations only
4. **Interface-based DI** - always program to interfaces
5. **DTOs at service boundary** - controllers receive/return DTOs, services map to/from entities
6. **Exception-based flow** - throw `NotFoundException`, `ValidationException` etc., handle via middleware
7. **Async all the way** - never block with `.Result` or `.Wait()`
8. **Single responsibility** - one service per domain aggregate
