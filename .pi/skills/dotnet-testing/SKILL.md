---
name: dotnet-testing
description: Testing patterns for .NET projects using xUnit, NSubstitute/Moq, and integration testing. Use when writing backend tests for .NET APIs.
---

# .NET Testing Patterns

## When to Use

Load this skill when writing tests for .NET backend projects.

## Folder Structure

```
tests/
├── {Project}.UnitTests/
│   ├── Handlers/
│   │   └── {Feature}/
│   │       ├── Create{Feature}HandlerTests.cs
│   │       └── Get{Feature}HandlerTests.cs
│   ├── Services/
│   │   └── {Feature}ServiceTests.cs
│   ├── Validators/
│   │   └── {Feature}ValidatorTests.cs
│   └── Helpers/
│       └── TestDataBuilder.cs
└── {Project}.IntegrationTests/
    ├── Controllers/
    │   └── {Feature}ControllerTests.cs
    ├── Fixtures/
    │   ├── WebApplicationFixture.cs
    │   └── DatabaseFixture.cs
    └── Helpers/
        └── HttpClientExtensions.cs
```

## Unit Test Pattern (xUnit)

```csharp
public class Create{Feature}HandlerTests
{
    private readonly Mock<IUnitOfWork> _unitOfWorkMock;
    private readonly Mock<IMapper> _mapperMock;
    private readonly Create{Feature}Handler _sut;

    public Create{Feature}HandlerTests()
    {
        _unitOfWorkMock = new Mock<IUnitOfWork>();
        _mapperMock = new Mock<IMapper>();
        _sut = new Create{Feature}Handler(_unitOfWorkMock.Object, _mapperMock.Object);
    }

    [Fact]
    public async Task Handle_ValidCommand_ReturnsCreatedResponse()
    {
        // Arrange
        var command = new Create{Feature}Command { Name = "Test" };
        var entity = new {Entity} { Id = 1, Name = "Test" };
        var expectedResponse = new {Feature}Response { Id = 1, Name = "Test" };

        _mapperMock.Setup(m => m.Map<{Entity}>(command)).Returns(entity);
        _mapperMock.Setup(m => m.Map<{Feature}Response>(entity)).Returns(expectedResponse);
        _unitOfWorkMock.Setup(u => u.SaveChangesAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(1);

        // Act
        var result = await _sut.Handle(command, CancellationToken.None);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(expectedResponse.Id, result.Id);
        Assert.Equal(expectedResponse.Name, result.Name);
        _unitOfWorkMock.Verify(u => u.SaveChangesAsync(It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task Handle_InvalidCommand_ThrowsValidationException()
    {
        // Arrange
        var command = new Create{Feature}Command { Name = "" };

        // Act & Assert
        await Assert.ThrowsAsync<ValidationException>(
            () => _sut.Handle(command, CancellationToken.None));
    }
}
```

## Validator Test Pattern

```csharp
public class Create{Feature}ValidatorTests
{
    private readonly Create{Feature}Validator _validator;

    public Create{Feature}ValidatorTests()
    {
        _validator = new Create{Feature}Validator();
    }

    [Theory]
    [InlineData("")]
    [InlineData(null)]
    [InlineData("   ")]
    public async Task Validate_EmptyName_ShouldFail(string name)
    {
        var command = new Create{Feature}Command { Name = name };
        var result = await _validator.ValidateAsync(command);
        Assert.False(result.IsValid);
        Assert.Contains(result.Errors, e => e.PropertyName == nameof(command.Name));
    }

    [Fact]
    public async Task Validate_ValidCommand_ShouldPass()
    {
        var command = new Create{Feature}Command { Name = "Valid Name" };
        var result = await _validator.ValidateAsync(command);
        Assert.True(result.IsValid);
    }

    [Fact]
    public async Task Validate_NameTooLong_ShouldFail()
    {
        var command = new Create{Feature}Command { Name = new string('a', 201) };
        var result = await _validator.ValidateAsync(command);
        Assert.False(result.IsValid);
    }
}
```

## Integration Test Pattern

```csharp
public class {Feature}ControllerTests : IClassFixture<WebApplicationFixture>
{
    private readonly HttpClient _client;
    private readonly WebApplicationFixture _fixture;

    public {Feature}ControllerTests(WebApplicationFixture fixture)
    {
        _fixture = fixture;
        _client = fixture.CreateClient();
    }

    [Fact]
    public async Task Create_ValidRequest_Returns201()
    {
        // Arrange
        var request = new Create{Feature}Request { Name = "Integration Test" };

        // Act
        var response = await _client.PostAsJsonAsync("/api/v1/{feature}", request);

        // Assert
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var result = await response.Content.ReadFromJsonAsync<{Feature}Response>();
        Assert.NotNull(result);
        Assert.Equal("Integration Test", result.Name);
    }

    [Fact]
    public async Task GetById_NonExistent_Returns404()
    {
        var response = await _client.GetAsync("/api/v1/{feature}/99999");
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Create_InvalidRequest_Returns400()
    {
        var request = new Create{Feature}Request { Name = "" };
        var response = await _client.PostAsJsonAsync("/api/v1/{feature}", request);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }
}
```

## WebApplicationFixture

```csharp
public class WebApplicationFixture : WebApplicationFactory<Program>, IAsyncLifetime
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureServices(services =>
        {
            // Replace real DB with in-memory for tests
            var descriptor = services.SingleOrDefault(
                d => d.ServiceType == typeof(DbContextOptions<AppDbContext>));
            if (descriptor != null) services.Remove(descriptor);

            services.AddDbContext<AppDbContext>(options =>
                options.UseInMemoryDatabase("TestDb_" + Guid.NewGuid()));
        });
    }

    public async Task InitializeAsync()
    {
        // Seed test data if needed
    }

    public Task DisposeAsync() => Task.CompletedTask;
}
```

## Key Rules

1. **Arrange-Act-Assert** - every test follows this structure
2. **One assertion per concept** - test one behavior per test method
3. **Descriptive names** - `MethodName_Scenario_ExpectedResult`
4. **Mock external dependencies** - never hit real databases in unit tests
5. **Use `[Theory]` with `[InlineData]`** - for parameterized tests
6. **Integration tests use WebApplicationFactory** - real HTTP pipeline
7. **Test the behavior, not implementation** - don't test private methods
8. **Cover edge cases** - null, empty, boundary values, concurrent access
