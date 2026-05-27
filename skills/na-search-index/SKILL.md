---
name: na-search-index
description: Azure Search index patterns for Nutrient Analysis sample tests. Use when adding, updating, or troubleshooting fields in the sample test search index - covers index definition, filtering, sorting, facets, population from entities, and delta updates.
---

# Nutrient Analysis - Azure Search Index

## When to Use

Load this skill when:

- Adding a new field to the sample test search index
- Modifying field capabilities (search, filter, sort, facet)
- Troubleshooting index population or delta updates
- Understanding how data flows from DB entities into the Azure Search index

## Architecture Overview

The Nutrient Analysis platform uses Azure Cognitive Search to power the sample tests grid. The index is:

- **Multi-tenant aware** - each record is indexed per-account (`ViewAsAccountCode`)
- **Populated via an indexer** that joins Sample, SampleTest, and related entities
- **Kept in sync** via delta updates (entity change events queued to Azure Service Bus)
- **Fully rebuildable** via the `AzureSearchIndexBuilder` Azure Function

## File Locations

All search index files live in the API project:

```
Nutrient-Analysis-API/src/Unity.NutrientAnalysis.Application/Search/
├── IndexDefinitionBase.cs                    # Base class with Id, IndexKey, DeveloperName
├── AzureSearchIndexNameKind.cs               # Enum of index names
├── AzureSearchConstants.cs                   # Shared constants
├── IndexBuilderFactory.cs                    # Factory for index builders
├── IndexReturnFieldsProvider.cs              # Controls which fields are returned
├── IIndexBuilder.cs                          # Interface for index creation
├── IIndexEntityUpdateProcessor.cs            # Interface for delta update processing
├── FpsRequestAzureSearchExtensions.cs        # Request/pagination helpers
├── DeltaUpdates/
│   └── DeltaUpdatesService.cs               # Blob-backed delta updates
├── DI/
│   ├── AzureSearchDependencyInjectionExtensions.cs
│   ├── IIndex.cs                            # Marker interface
│   ├── IIndexer.cs                          # Marker interface
│   └── IIndexRepository.cs                  # Marker interface
└── SampleTests/
    ├── SampleTestIndexDefinition.cs          # ★ Field definitions (schema)
    ├── SampleTestIndexer.cs                  # ★ Population logic (CreateIndexRecord)
    ├── SampleTestIndexRepository.cs          # ★ Data queries for population
    ├── SampleTestIndex.cs                    # Search client wrapper
    ├── SampleTestIndexFilterFields.cs        # ★ Filter enum
    ├── SampleTestIndexFilterStatementFactory.cs  # ★ Filter field mapping
    ├── SampleTestIndexSortFields.cs          # ★ Sort enum
    ├── SampleTestIndexSortFieldsTransformer.cs   # ★ Sort field mapping
    ├── SampleTestIndexFacetFields.cs         # Facet enum
    ├── SampleTestIndexFacetFieldTransformer.cs   # Facet field mapping
    └── Models/
        ├── SampleTestQueryResult.cs          # Joined query result model
        ├── SampleTestIdQueryResult.cs
        ├── SharedSampleQueryResult.cs
        ├── NutrientProfileItem.cs
        └── NutrientSpecificationIdModel.cs
```

Related files outside `Search/`:

```
Nutrient-Analysis-API/src/
├── Unity.NutrientAnalysis.Domain/Entities/Sample.cs       # Source entity
├── Unity.NutrientAnalysis.Domain/Entities/SampleTest.cs   # Source entity
├── Unity.NutrientAnalysis.Persistence/Configurations/SampleConfiguration.cs  # EF mapping
├── Unity.NutrientAnalysis.Api/Options/SampleTestsAzureSearchOptions.cs
└── functions/
    ├── AzureSearchIndexBuilder/              # Full index rebuild function
    └── AzureSearchIndexer/                   # Delta update processor function
```

## Adding a New Field - Step by Step

### Step 1: Ensure the Source Property Exists

The field must exist on a domain entity. Check `Sample.cs` or `SampleTest.cs`.

If the DB column exists (via migration) but the entity property is missing, add it:

```csharp
// Domain/Entities/Sample.cs
public string? NewFieldName { get; set; }
```

Then add EF configuration:

```csharp
// Persistence/Configurations/SampleConfiguration.cs
builder.Property(sample => sample.NewFieldName).HasMaxLength(64).IsRequired(false);
```

### Step 2: Add the Field to the Index Definition

Open `SampleTestIndexDefinition.cs` and add the property with Azure Search attributes.

**Choose the right attribute based on capabilities needed:**

| Capability | Use `SearchableField` | Use `SimpleField` |
|---|---|---|
| Full-text search (free-text) | Yes | No |
| Exact filter (`eq`, `ne`) | `IsFilterable = true` | `IsFilterable = true` |
| Sort | `IsSortable = true` | `IsSortable = true` |
| Facet (aggregation counts) | `IsFacetable = true` (on SimpleField) | `IsFacetable = true` |
| Range queries | N/A | `IsFilterable = true` |

**Common patterns by data type:**

```csharp
// String field - searchable, filterable, sortable (most common for names)
[SearchableField(IsFilterable = true, IsSortable = true, AnalyzerName = LexicalAnalyzerName.Values.StandardLucene)]
public string? NewFieldName { get; set; }

// String field - filterable + facetable (for codes, enums, IDs)
[SimpleField(IsFilterable = true, IsSortable = true, IsFacetable = true)]
public string? NewFieldCode { get; set; }

// Integer ID - filterable + facetable
[SimpleField(IsFilterable = true, IsFacetable = true)]
public int? NewEntityId { get; set; }

// Date field - filterable + sortable
[SimpleField(IsFilterable = true, IsSortable = true)]
public DateTime? NewDate { get; set; }

// Boolean field - filterable + sortable
[SimpleField(IsFilterable = true, IsSortable = true, IsFacetable = true)]
public bool NewFlag { get; set; }

// Numeric field - sortable only (used for numeric sort of string IDs)
[SimpleField(IsSortable = true)]
public int? NewFieldNum { get; set; }
```

### Step 3: Add to Filter Fields Enum

If the field should be **filterable**, add it to `SampleTestIndexFilterFields.cs`:

```csharp
public enum SampleTestIndexFilterFields
{
    // ... existing fields ...
    NewFieldName,
}
```

### Step 4: Add to Sort Fields Enum

If the field should be **sortable**, add it to `SampleTestIndexSortFields.cs`:

```csharp
public enum SampleTestIndexSortFields
{
    // ... existing fields ...
    NewFieldName,
}
```

### Step 5: Add Filter Statement Mapping

Register the filter in `SampleTestIndexFilterStatementFactory.cs` in the `Create` method with `AzureSearchFilterOperator`:

```csharp
// For string fields:
SampleTestIndexFilterFields.NewFieldName => new StringFilterStatementBuilderSelector(
    nameof(SampleTestIndexDefinition.NewFieldName), filterOperator),

// For numeric fields:
SampleTestIndexFilterFields.NewEntityId => new NumberFilterBuilderSelector(
    nameof(SampleTestIndexDefinition.NewEntityId), filterOperator),

// For boolean fields:
SampleTestIndexFilterFields.NewFlag => new BooleanFilterBuilderSelector(
    nameof(SampleTestIndexDefinition.NewFlag), filterOperator),

// For date fields:
SampleTestIndexFilterFields.NewDate => new DateFilterBuilderSelector(
    nameof(SampleTestIndexDefinition.NewDate), filterOperator, new TimeSpan(0)),
```

### Step 6: Add Sort Field Mapping

Register sorting in `SampleTestIndexSortFieldsTransformer.cs`:

```csharp
SampleTestIndexSortFields.NewFieldName => nameof(SampleTestIndexDefinition.NewFieldName),
```

**Note:** Some sort fields resolve to a different index field (e.g., `SampleTestId` sorts by `SampleTestIdNum` for numeric ordering). Use this when you need the sort behavior to differ from the display field.

### Step 7: Add Facet (Optional)

If the field needs faceting (aggregated counts in filter panels), add to `SampleTestIndexFacetFields.cs` and `SampleTestIndexFacetFieldTransformer.cs`:

```csharp
// SampleTestIndexFacetFields.cs
public enum SampleTestIndexFacetFields
{
    // ... existing ...
    NewFieldName,
}

// SampleTestIndexFacetFieldTransformer.cs - FromField method:
SampleTestIndexFacetFields.NewFieldName => nameof(SampleTestIndexDefinition.NewFieldName),

// SampleTestIndexFacetFieldTransformer.cs - ToField method:
nameof(SampleTestIndexDefinition.NewFieldName) => SampleTestIndexFacetFields.NewFieldName,
```

**Important:** Facetable fields must use `[SimpleField(IsFacetable = true)]` - `SearchableField` does NOT support facets.

### Step 8: Populate the Field in the Indexer

Open `SampleTestIndexer.cs` and find the `CreateIndexRecord` method. Add the mapping:

```csharp
private static SampleTestIndexDefinition CreateIndexRecord(...)
{
    var record = new SampleTestIndexDefinition
    {
        // ... existing mappings ...

        // From Sample entity:
        NewFieldName = queryResult.Sample.NewFieldName,

        // From SampleTest entity:
        NewFieldName = queryResult.Test.NewFieldName,

        // From a related entity (e.g., Lab, Material, Supplier):
        NewFieldName = queryResult.Lab?.NewFieldName,

        // Computed/derived:
        NewFieldName = string.Join(", ", queryResult.Supplier?.City, queryResult.Supplier?.State),
    };
    return record;
}
```

**Data source mapping:**

| Source | Access Pattern |
|--------|--------------|
| Sample fields | `queryResult.Sample.{Property}` |
| SampleTest fields | `queryResult.Test.{Property}` |
| Lab | `queryResult.Lab?.{Property}` |
| Material | `queryResult.Material?.{Property}` |
| Supplier | `queryResult.Supplier?.{Property}` |
| Container | `queryResult.Container?.{Property}` |
| User | `queryResult.User?.{Property}` |
| Account | `queryResult.AccountAttribute.{Property}` |
| AccountMaterial | `accountMaterial?.{Property}` (local variable) |
| AccountSupplier | `accountSupplier?.{Property}` (local variable) |
| Device | `queryResult.Device?.{Property}` |
| ProductionLine | `queryResult.ProductionLine?.{Property}` |
| FeedType | `queryResult.FeedType?.{Property}` |
| SpeciesType | `queryResult.SpeciesType?.{Property}` |
| District | `queryResult.District?.{Property}` |
| Tenant | `queryResult.Tenant?.{Property}` |
| Source Integration Provider | `queryResult.SourceIntegrationProvider?.{Property}` |

### Step 9: Add to Query Result (If New Entity Join Needed)

If the field comes from a new entity not already in `SampleTestQueryResult`, you must:

1. Add the property to `SampleTestQueryResult.cs`
2. Add the join in `SampleTestIndexRepository.BuildSampleTestQuery()`
3. Add the repository interface to `SampleTestIndexer` constructor

This is rarely needed - most fields come from already-joined entities.

## Delta Updates - How Changes Propagate

When an entity is saved, the system tracks the change and publishes it to Azure Service Bus. The `AzureSearchIndexer` function processes these messages:

1. Entity save triggers `ISearchIndexEntity` event tracking
2. Event is published to Service Bus queue
3. `IndexEntityUpdatesListener` receives the message
4. Routes to `SampleTestIndexer.ProcessUpdatesAsync(typeName, operationType, keys)`
5. Indexer determines affected sample test IDs
6. Re-queries and re-indexes only affected records

**Supported entity types for delta updates** (from `ProcessUpdatesAsync`):

- `SampleTest` - direct update
- `Sample` - updates all sample tests for that sample
- `Material` - updates all sample tests using that material
- `AccountMaterial` - updates for specific account
- `Supplier` - updates all sample tests using that supplier
- `AccountSupplier` - updates for specific account
- `Container`, `Lab`, `Device`, `ProductionLine` - updates affected sample tests
- `District`, `User`, `FeedType`, `SpeciesType` - updates affected sample tests
- `AnalyteProfileItem`, `NutrientSpecification` - recalculates outliers
- `SharedSampleAccountMapping` - updates shared sample visibility
- `AccountAttribute` - re-indexes all records for that account

**If your new field comes from `Sample` or `SampleTest`**, delta updates work automatically - no extra code needed. The existing `ProcessSampleUpdates` / `ProcessSampleTestUpdatesAsync` handlers will re-index the record.

**If your new field comes from a NEW entity type**, you must add a case to `ProcessUpdatesAsync` and implement the handler method.

## Full Index Repopulation

After adding new fields to a deployed index, a full repopulation is needed:

1. **Via API endpoint**: POST to the repopulate endpoint (triggers Azure Function)
2. **Via Azure Function**: `AzureSearchIndexBuilder` function - triggered manually or by message
3. **Process**: Creates index if not exists, then iterates all tenants/accounts/ingredients to populate

The `PopulateIndexAsync` method handles batching, parallelism, and retry logic automatically.

## Key Rules

1. **Always add to BOTH filter AND sort** - if a field is user-visible, it should support both
2. **Use `SearchableField` for free-text search** - names, descriptions, codes that users type to search
3. **Use `SimpleField` for exact match/facets** - IDs, enums, booleans, dates
4. **StandardLucene analyzer** - always use `LexicalAnalyzerName.Values.StandardLucene` for searchable string fields
5. **Nullable types** - most index fields should be `string?` / `int?` / `DateTime?` since data may not exist
6. **No migration needed for index changes** - the index schema is derived from `SampleTestIndexDefinition` attributes at runtime
7. **DB migration IS needed** if adding a new entity property that doesn't exist yet
8. **Test locally** - the `DeveloperName` field in `IndexDefinitionBase` scopes local dev records

## Checklist for New Field

- [ ] Entity property exists (Domain layer)
- [ ] EF configuration added (Persistence layer)
- [ ] `SampleTestIndexDefinition` - field with correct attributes
- [ ] `SampleTestIndexFilterFields` - enum value added
- [ ] `SampleTestIndexSortFields` - enum value added
- [ ] `SampleTestIndexFilterStatementFactory` - filter mapping added
- [ ] `SampleTestIndexSortFieldsTransformer` - sort mapping added
- [ ] `SampleTestIndexFacetFields` + transformer - (only if faceting needed)
- [ ] `SampleTestIndexer.CreateIndexRecord` - population from query result
- [ ] Solution builds without errors
- [ ] Index repopulation tested after deployment
