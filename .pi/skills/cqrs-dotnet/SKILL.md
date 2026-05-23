---
name: cqrs-dotnet
description: Implementation patterns for .NET CQRS architecture using CDS-CQRS and CDS-URF libraries. Use when implementing backend features in projects that follow Command/Query Responsibility Segregation.
---

# CQRS .NET Implementation Pattern

## When to Use

Load this skill when the project's architecture specifies `pattern: cqrs` or mentions CDS-CQRS.

## Folder Structure

```
src/
├── Commands/
│   └── {Feature}/
│       └── {Action}Command.cs         # Immutable command with properties
├── Queries/
│   └── {Feature}/
│       └── {Action}Query.cs           # Query request object
├── Handlers/
│   └── {Feature}/
│       ├── {Action}CommandHandler.cs   # Business logic for commands
│       └── {Action}QueryHandler.cs     # Data retrieval logic
├── Validators/
│   └── {Feature}/
│       └── {Action}Validator.cs        # FluentValidation rules
├── DTOs/
│   ├── Requests/
│   │   └── {Feature}/
│   │       └── {Action}Request.cs
│   └── Responses/
│   │   └── {Feature}/
│   │       └── {Action}Response.cs
├── Entities/
│   └── {Entity}.cs
├── EntityConfigurations/
│   └── {Entity}Configuration.cs       # EF Fluent API
├── Controllers/
│   └── {Feature}Controller.cs
└── Extensions/
    └── ServiceCollectionExtensions.cs  # DI registration
```

## Command Pattern

```csharp
// Commands/{Feature}/Create{Feature}Command.cs
public class Create{Feature}Command : ICommand<{Feature}Response>
{
    public string Name { get; init; }
    public int SomeProperty { get; init; }
}
```

## Query Pattern

```csharp
// Queries/{Feature}/Get{Feature}Query.cs
public class Get{Feature}Query : IQuery<{Feature}Response>
{
    public int Id { get; init; }
}

// Queries/{Feature}/Get{Feature}ListQuery.cs
public class Get{Feature}ListQuery : IQuery<PagedResult<{Feature}ListResponse>>
{
    public int Page { get; init; } = 1;
    public int PageSize { get; init; } = 20;
    public string? SearchTerm { get; init; }
}
```

## Handler Pattern

```csharp
// Handlers/{Feature}/Create{Feature}Handler.cs
public class Create{Feature}Handler : ICommandHandler<Create{Feature}Command, {Feature}Response>
{
    private readonly IUnitOfWork _unitOfWork;
    private readonly IMapper _mapper;

    public Create{Feature}Handler(IUnitOfWork unitOfWork, IMapper mapper)
    {
        _unitOfWork = unitOfWork;
        _mapper = mapper;
    }

    public async Task<{Feature}Response> Handle(Create{Feature}Command command, CancellationToken ct)
    {
        var entity = _mapper.Map<{Entity}>(command);
        _unitOfWork.Repository<{Entity}>().Insert(entity);
        await _unitOfWork.SaveChangesAsync(ct);
        return _mapper.Map<{Feature}Response>(entity);
    }
}
```

## Validator Pattern

```csharp
// Validators/{Feature}/Create{Feature}Validator.cs
public class Create{Feature}Validator : AbstractValidator<Create{Feature}Command>
{
    public Create{Feature}Validator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage("Name is required")
            .MaximumLength(200).WithMessage("Name must not exceed 200 characters");
    }
}
```

## Controller Pattern

```csharp
[ApiController]
[Route("api/v{version:apiVersion}/[controller]")]
[ApiVersion("1.0")]
[Authorize]
public class {Feature}Controller : BaseController
{
    [HttpPost]
    [ProducesResponseType(typeof({Feature}Response), StatusCodes.Status201Created)]
    public async Task<IActionResult> Create([FromBody] Create{Feature}Request request)
    {
        var command = Mapper.Map<Create{Feature}Command>(request);
        var result = await Mediator.Send(command);
        return CreatedAtAction(nameof(GetById), new { id = result.Id }, result);
    }

    [HttpGet("{id}")]
    [ProducesResponseType(typeof({Feature}Response), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id)
    {
        var query = new Get{Feature}Query { Id = id };
        var result = await Mediator.Send(query);
        return Ok(result);
    }

    [HttpGet]
    [ProducesResponseType(typeof(PagedResult<{Feature}ListResponse>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetList([FromQuery] Get{Feature}ListQuery query)
    {
        var result = await Mediator.Send(query);
        return Ok(result);
    }

    [HttpPut("{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Update(int id, [FromBody] Update{Feature}Request request)
    {
        var command = Mapper.Map<Update{Feature}Command>(request);
        command.Id = id;
        await Mediator.Send(command);
        return NoContent();
    }

    [HttpDelete("{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Delete(int id)
    {
        await Mediator.Send(new Delete{Feature}Command { Id = id });
        return NoContent();
    }
}
```

## Entity Configuration

```csharp
public class {Entity}Configuration : IEntityTypeConfiguration<{Entity}>
{
    public void Configure(EntityTypeBuilder<{Entity}> builder)
    {
        builder.ToTable("{TableName}");
        builder.HasKey(e => e.Id);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(200);
        // Add indexes, relationships, etc.
    }
}
```

## DI Registration

```csharp
// Register in ServiceCollectionExtensions or Startup.cs
services.AddScoped<ICommandHandler<Create{Feature}Command, {Feature}Response>, Create{Feature}Handler>();
services.AddScoped<IQueryHandler<Get{Feature}Query, {Feature}Response>, Get{Feature}Handler>();
```

## Key Rules

1. **One handler per command/query** - never combine multiple operations
2. **Commands mutate, Queries read** - strict separation
3. **Validators run before handlers** - via pipeline behavior
4. **Use IUnitOfWork** from CDS-URF for data access
5. **Return DTOs, never entities** - map at the handler level
6. **Async all the way** - never `.Result` or `.Wait()`
7. **CancellationToken** - always pass through from controller to handler
8. **HTTP status codes**: 201 (create), 200 (read), 204 (update/delete), 400 (validation), 404 (not found)
