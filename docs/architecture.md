# Architecture

## Overview

Flutter Catalog Feature is a reusable package embedded in a host Flutter application. It separates catalog rules, presentation state, data access, and external infrastructure.

![Flutter Catalog Feature architecture overview](diagrams/architecture-overview.svg)

The overview shows the host boundary and the feature layers. Catalog items are loaded independently by group; pagination is not implemented. The diagram is a high-level view and does not show the item-scoped `CatalogItemDetailsCubit`.

## Dependency direction

![Dependency flow and repository abstractions](diagrams/dependency-flow.svg)

The diagram shows presentation use-case calls and data implementations of domain repository contracts. It is a high-level view: the presentation box lists `CatalogCubit` and `FavoritesCubit` but omits the item-scoped `CatalogItemDetailsCubit`.

## Layers

| Layer | Responsibility | Main components |
|---|---|---|
| Presentation | Render catalog UI and translate interactions into controller operations | Pages, widgets, components, Cubits |
| Domain | Express catalog rules and repository contracts | Entities, use cases, repository interfaces |
| Data | Implement domain contracts and coordinate persistence/network access | Models, mappers, repositories, local and remote data sources |
| Infrastructure | Provide external technologies | Drift/SQLite, Dio, GetIt, connectivity_plus |

The host application owns authentication, app-level navigation, API environment configuration, and host-specific destinations.

## Domain model

| Entity | Responsibility |
|---|---|
| `GroupEntity` | Represents a catalog group |
| `CatalogItemEntity` | Represents an item belonging to exactly one group through `groupId` |
| `FavoriteEntity` | Associates a `userId` with a `catalogItemId` |

Favorite status is not stored on `CatalogItemEntity` because it is user-specific.

## Presentation

The feature exposes:

- `CatalogPage` for catalog groups.
- `GroupCatalogPage` for one group's items.
- `CatalogItemDetailsPage` for one selected item.
- `FavoritesPage` for the current user's favorites.
- `CatalogFeature` to provide shared `CatalogCubit` and `FavoritesCubit` providers.

`CatalogItemDetailsCubit` is item scoped and created through a parameterized GetIt factory. Navigation remains a host responsibility.

## Domain and data

Domain code contains entities, use cases, repository contracts, and shared `Result<T>`/failure types. It does not import Flutter widgets, Drift, Dio, GetIt, or infrastructure exceptions.

The data layer implements repository contracts and coordinates Drift local sources, Dio remote sources, model/entity mapping, exception-to-failure translation, and favorite synchronization metadata. See [Data layer](data-layer.md) for storage details.

## Dependency injection

`initCatalogDependencies` registers feature dependencies in the host-provided GetIt container:

```dart
initCatalogDependencies(
  getIt: getIt,
  baseUrl: apiBaseUrl,
);
```

| Registration | Lifetime |
|---|---|
| Core services and data sources | Lazy singleton |
| Repositories and use cases | Lazy singleton |
| `CatalogCubit` | Factory |
| `FavoritesCubit` | Parameterized factory with `userId` |
| `CatalogItemDetailsCubit` | Parameterized factory with `itemId` |

`NetworkInfo` is registered as a connectivity abstraction, but current repository requests are not gated by connectivity state.

Place `CatalogFeature` above `MaterialApp` so host-created routes remain below the shared Catalog and Favorites providers.

## Boundaries

The feature does not implement authentication, app-level routing, catalog administration, or a production backend. It implements local-first reads and pending-favorite bookkeeping, but not a lifecycle-independent background synchronization service.
