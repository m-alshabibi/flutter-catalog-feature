# Data layer

## Overview

The data layer implements domain repository contracts and isolates Drift and Dio from presentation and domain code.

| Component | Responsibility |
|---|---|
| Local data sources | Read and write Drift records |
| Remote data sources | Retrieve and update catalog/favorite data through Dio |
| Models and mappers | Convert database/transport representations and domain entities |
| Repository implementations | Coordinate data sources and return `Result<T>` values |
| `AppDatabase` | Owns the Drift schema and migration strategy |

## Local persistence

Drift stores catalog and favorite data in SQLite. The database uses schema version 2 and enables foreign keys before opening.

![Current catalog entity relationship diagram](diagrams/erd.svg)

This diagram is a logical model, not an exact schema drawing. Two details differ from the Drift declarations: `gallery` is stored by a newline-joining converter (not JSON), and the diagram omits the unique key on (`userId`, `catalogItemId`) in the favorites table. The table declarations remain authoritative.

| Table | Key fields and relationships |
|---|---|
| `groups` | `id` primary key; catalog display and ordering fields |
| `catalog_items` | `id` primary key; `groupId` foreign key references `groups.id` |
| `favorites` | `id` primary key; `userId`; `catalogItemId` foreign key; `isSynced`; `isDeleted` |

`favorites` has a unique key on (`userId`, `catalogItemId`). Deleting a group or item cascades to dependent local rows where the schema declares the foreign-key action.

## Offline behavior

Catalog and favorite reads use local Drift data first. Where a Cubit performs a refresh, it emits cached data before the remote result when available, then re-reads the local database after successful synchronization.

A remote refresh failure does not discard cached state. It produces an initial failure only when no usable local data is available.

Favorite additions and removals update local records first. The repository then attempts pending-favorite synchronization on a best-effort basis. If synchronization fails, the operation remains marked pending for a later refresh/synchronization pass.

## Favorite synchronization

The implementation provides pending-operation bookkeeping, not a lifecycle-independent synchronization service.

| Field | Behavior |
|---|---|
| `isSynced` | False for a local pending change; true after successful remote synchronization |
| `isDeleted` | Marks a pending removal so synchronization performs the remote delete |

When refreshing favorites, the repository:

1. Synchronizes pending local additions/removals.
2. Fetches favorites for the supplied `userId`.
3. Resolves referenced catalog items; missing items are fetched and their parent groups are ensured.
4. Replaces the local synchronized favorites snapshot for that user.

Pending synchronization is serialized per `userId` inside `FavoriteRepositoryImpl`.

## Repository behavior

| Repository | Implemented behavior |
|---|---|
| `GroupRepository` | Local reads and remote refresh with local synchronization |
| `CatalogItemRepository` | Local reads, item-by-ID fallback, per-group refresh, and catalog synchronization |
| `FavoriteRepository` | Local favorite reads/mutations and remote refresh/synchronization |

Item lookup by IDs reads cached items before fetching missing IDs remotely. The implementation verifies or refreshes parent groups before caching fetched items.

## Remote communication

Dio is configured through `DioClient` using the `baseUrl` supplied to `initCatalogDependencies`. Remote data sources isolate endpoint and serialization details from repositories and use cases.

The API contract must match the remote data-source methods and models. The mock API used during development is not a production backend.

## Error handling

Repositories convert application and unexpected exceptions into the shared `Result<T>`/failure model. Cubits distinguish initial loading failures from refresh failures while cached content remains available.

## Web assets

The host must serve the assets referenced by `DriftWebOptions`:

- `sqlite3.wasm`
- `drift_worker.js`

Verify their paths and versions for the target host build before release.
