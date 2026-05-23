---
name: angular-ui
description: Implementation patterns for Angular frontend applications. Use when implementing UI features in projects using Angular with TypeScript.
---

# Angular UI Implementation Pattern

## When to Use

Load this skill when the project's frontend uses Angular (any version 14+).

## Folder Structure

```
src/app/
├── features/
│   └── {feature}/
│       ├── {feature}.module.ts              # Feature module (or standalone)
│       ├── {feature}-routing.module.ts      # Feature routes
│       ├── components/
│       │   ├── {feature}-list/
│       │   │   ├── {feature}-list.component.ts
│       │   │   ├── {feature}-list.component.html
│       │   │   ├── {feature}-list.component.scss
│       │   │   └── {feature}-list.component.spec.ts
│       │   └── {feature}-detail/
│       │       └── ...
│       ├── services/
│       │   └── {feature}.service.ts
│       ├── models/
│       │   └── {feature}.model.ts
│       └── store/                           # If using NgRx/state management
│           ├── {feature}.actions.ts
│           ├── {feature}.reducer.ts
│           ├── {feature}.effects.ts
│           └── {feature}.selectors.ts
├── shared/
│   ├── components/                          # Reusable components
│   ├── directives/
│   ├── pipes/
│   └── services/
└── core/
    ├── interceptors/
    ├── guards/
    └── services/
```

## Component Pattern

```typescript
// features/{feature}/components/{feature}-list/{feature}-list.component.ts
@Component({
  selector: 'app-{feature}-list',
  templateUrl: './{feature}-list.component.html',
  styleUrls: ['./{feature}-list.component.scss'],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class {Feature}ListComponent implements OnInit, OnDestroy {
  private destroy$ = new Subject<void>();

  items$: Observable<{Feature}[]>;
  loading$ = new BehaviorSubject<boolean>(false);

  constructor(
    private {feature}Service: {Feature}Service,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadItems();
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }

  private loadItems(): void {
    this.loading$.next(true);
    this.items$ = this.{feature}Service.getAll().pipe(
      finalize(() => this.loading$.next(false)),
      takeUntil(this.destroy$)
    );
  }

  onItemClick(item: {Feature}): void {
    this.router.navigate(['{feature}', item.id]);
  }
}
```

## Service Pattern

```typescript
// features/{feature}/services/{feature}.service.ts
@Injectable({ providedIn: 'root' })
export class {Feature}Service {
  private readonly baseUrl = `${environment.apiUrl}/api/v1/{feature}`;

  constructor(private http: HttpClient) {}

  getAll(params?: {Feature}FilterParams): Observable<PagedResult<{Feature}>> {
    return this.http.get<PagedResult<{Feature}>>(this.baseUrl, { params: toHttpParams(params) });
  }

  getById(id: number): Observable<{Feature}> {
    return this.http.get<{Feature}>(`${this.baseUrl}/${id}`);
  }

  create(request: Create{Feature}Request): Observable<{Feature}> {
    return this.http.post<{Feature}>(this.baseUrl, request);
  }

  update(id: number, request: Update{Feature}Request): Observable<{Feature}> {
    return this.http.put<{Feature}>(`${this.baseUrl}/${id}`, request);
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
```

## Model Pattern

```typescript
// features/{feature}/models/{feature}.model.ts
export interface {Feature} {
  id: number;
  name: string;
  createdAt: string;
  updatedAt: string;
}

export interface Create{Feature}Request {
  name: string;
}

export interface Update{Feature}Request {
  name: string;
}

export interface {Feature}FilterParams {
  page?: number;
  pageSize?: number;
  searchTerm?: string;
}
```

## Template Pattern

```html
<!-- {feature}-list.component.html -->
<div class="page-container">
  <div class="page-header">
    <h1>{{ title }}</h1>
    <button mat-raised-button color="primary" (click)="onCreate()">
      <mat-icon>add</mat-icon> Create New
    </button>
  </div>

  <div *ngIf="loading$ | async" class="loading-spinner">
    <mat-spinner diameter="40"></mat-spinner>
  </div>

  <div *ngIf="items$ | async as items">
    <mat-table [dataSource]="items">
      <!-- Column definitions -->
    </mat-table>
  </div>
</div>
```

## Key Rules

1. **Check CDS-UI-Library first** - never create a component that already exists in shared library
2. **OnPush change detection** - use on all components unless there's a specific reason not to
3. **Unsubscribe from observables** - use `takeUntil(destroy$)` or async pipe
4. **Lazy load feature modules** - each feature has its own routing module
5. **Smart/dumb components** - containers handle logic, presentational components are pure inputs/outputs
6. **Type everything** - no `any` types, define interfaces for all data shapes
7. **Use environment files** - never hardcode API URLs
8. **Follow existing patterns** - check how other features are structured in the same project
