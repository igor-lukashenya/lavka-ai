---
name: react-ui
description: Implementation patterns for React frontend applications with TypeScript. Use when implementing UI features in projects using React.
---

# React UI Implementation Pattern

## When to Use

Load this skill when the project's frontend uses React with TypeScript.

## Folder Structure

```
src/
├── features/
│   └── {feature}/
│       ├── components/
│       │   ├── {Feature}List.tsx
│       │   ├── {Feature}Detail.tsx
│       │   ├── {Feature}Form.tsx
│       │   └── {Feature}Card.tsx
│       ├── hooks/
│       │   └── use{Feature}.ts
│       ├── services/
│       │   └── {feature}.service.ts
│       ├── types/
│       │   └── {feature}.types.ts
│       └── index.ts                    # Public API barrel export
├── shared/
│   ├── components/
│   ├── hooks/
│   ├── utils/
│   └── types/
├── services/
│   └── api.ts                          # Base API client (axios/fetch)
└── routes/
    └── index.tsx
```

## Component Pattern

```tsx
// features/{feature}/components/{Feature}List.tsx
import { useState, useEffect } from 'react';
import { use{Feature} } from '../hooks/use{Feature}';
import { {Feature} } from '../types/{feature}.types';

interface {Feature}ListProps {
  onSelect?: (item: {Feature}) => void;
}

export function {Feature}List({ onSelect }: {Feature}ListProps) {
  const { items, isLoading, error, refetch } = use{Feature}();

  if (isLoading) return <LoadingSpinner />;
  if (error) return <ErrorMessage error={error} onRetry={refetch} />;

  return (
    <div className="{feature}-list">
      <div className="page-header">
        <h1>{Feature}s</h1>
        <Button variant="primary" onClick={() => navigate('/{feature}/new')}>
          Create New
        </Button>
      </div>

      <div className="list-grid">
        {items.map((item) => (
          <{Feature}Card
            key={item.id}
            item={item}
            onClick={() => onSelect?.(item)}
          />
        ))}
      </div>
    </div>
  );
}
```

## Custom Hook Pattern

```tsx
// features/{feature}/hooks/use{Feature}.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { {feature}Service } from '../services/{feature}.service';
import { Create{Feature}Request, {Feature}FilterParams } from '../types/{feature}.types';

export function use{Feature}(params?: {Feature}FilterParams) {
  return useQuery({
    queryKey: ['{feature}', params],
    queryFn: () => {feature}Service.getAll(params),
  });
}

export function use{Feature}ById(id: number) {
  return useQuery({
    queryKey: ['{feature}', id],
    queryFn: () => {feature}Service.getById(id),
    enabled: !!id,
  });
}

export function useCreate{Feature}() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: Create{Feature}Request) => {feature}Service.create(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['{feature}'] });
    },
  });
}

export function useUpdate{Feature}() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: number; data: Update{Feature}Request }) =>
      {feature}Service.update(id, data),
    onSuccess: (_, { id }) => {
      queryClient.invalidateQueries({ queryKey: ['{feature}', id] });
      queryClient.invalidateQueries({ queryKey: ['{feature}'] });
    },
  });
}

export function useDelete{Feature}() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (id: number) => {feature}Service.delete(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['{feature}'] });
    },
  });
}
```

## Service Pattern

```tsx
// features/{feature}/services/{feature}.service.ts
import { apiClient } from '@/services/api';
import { {Feature}, Create{Feature}Request, Update{Feature}Request, PagedResult } from '../types/{feature}.types';

const BASE_URL = '/api/v1/{feature}';

export const {feature}Service = {
  getAll: (params?: {Feature}FilterParams): Promise<PagedResult<{Feature}>> =>
    apiClient.get(BASE_URL, { params }),

  getById: (id: number): Promise<{Feature}> =>
    apiClient.get(`${BASE_URL}/${id}`),

  create: (data: Create{Feature}Request): Promise<{Feature}> =>
    apiClient.post(BASE_URL, data),

  update: (id: number, data: Update{Feature}Request): Promise<{Feature}> =>
    apiClient.put(`${BASE_URL}/${id}`, data),

  delete: (id: number): Promise<void> =>
    apiClient.delete(`${BASE_URL}/${id}`),
};
```

## Types Pattern

```tsx
// features/{feature}/types/{feature}.types.ts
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

## Form Pattern

```tsx
// features/{feature}/components/{Feature}Form.tsx
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';

const {feature}Schema = z.object({
  name: z.string().min(1, 'Name is required').max(200),
});

type {Feature}FormData = z.infer<typeof {feature}Schema>;

interface {Feature}FormProps {
  defaultValues?: Partial<{Feature}FormData>;
  onSubmit: (data: {Feature}FormData) => void;
  isLoading?: boolean;
}

export function {Feature}Form({ defaultValues, onSubmit, isLoading }: {Feature}FormProps) {
  const { register, handleSubmit, formState: { errors } } = useForm<{Feature}FormData>({
    resolver: zodResolver({feature}Schema),
    defaultValues,
  });

  return (
    <form onSubmit={handleSubmit(onSubmit)}>
      <FormField
        label="Name"
        error={errors.name?.message}
        {...register('name')}
      />
      <Button type="submit" loading={isLoading}>
        Save
      </Button>
    </form>
  );
}
```

## Key Rules

1. **Function components only** - no class components
2. **Custom hooks for data fetching** - use React Query / TanStack Query
3. **Type everything** - no `any`, define interfaces for all props and data
4. **Collocate related code** - keep feature files together, not by type
5. **Barrel exports** - each feature has an `index.ts` exporting public API
6. **Form validation** - use react-hook-form + zod for type-safe validation
7. **Error boundaries** - wrap feature routes in error boundaries
8. **Follow existing patterns** - check how other features are structured before creating new ones
9. **Use existing shared components** - check shared/ directory first
