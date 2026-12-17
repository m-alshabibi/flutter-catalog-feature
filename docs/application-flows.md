# Application flows

## Startup and feature scope

1. The host initializes GetIt and calls `initCatalogDependencies` with an API base URL.
2. The host obtains the current `userId` from authentication/session state.
3. The host places `CatalogFeature` above `MaterialApp`.
4. `CatalogFeature` creates `CatalogCubit` and `FavoritesCubit` and starts their initial loads.

The feature does not determine the active user or own authentication.

## Catalog and group loading

`CatalogCubit.loadCatalog()` reads groups locally, emits them when available, and attempts a remote refresh. The catalog flow also loads items for a group independently and refreshes loaded groups sequentially.

![Catalog loading and per-group item refresh sequence](diagrams/catalog-sequence.png)

The sequence is a broad illustration of the local-first catalog path. Its “Refresh Entire Catalog” label is imprecise: the current controller refreshes groups and then refreshes loaded groups one at a time; it does not call the unused whole-catalog refresh use case.

![Group loading and refresh sequence](diagrams/group-sequence.png)

This sequence depicts group retrieval and refresh through `GroupRepository` and its data sources. It complements the catalog sequence; it does not describe loading an individual group's items.

The host receives group selection through `CatalogPage.onGroupTap` and owns the resulting route.

## Item details

The host opens `CatalogItemDetailsPage` with the selected item's `itemId` and an `onOpenItem` callback. The details Cubit loads one item by ID.

The repository reads the local database first and fetches remotely only on a local miss. Before caching a fetched item, it verifies or refreshes the item's parent group.

## Favorites

`FavoritesCubit` is parameterized by `userId` and loads local favorite catalog items before attempting remote synchronization.

An add operation creates or updates a local favorite record, attempts pending-favorite synchronization, updates favorite IDs, and re-reads resolved favorite items. A remove operation updates local state and removes the item from the current favorite item list.

![Favorites synchronization sequence](diagrams/favorites-sequence.png)

The sequence shows pending changes being sent before remote favorites are fetched and resolved to catalog items. Synchronization is invoked by repository mutation/refresh paths; it is not a lifecycle-independent background service.

## Navigation and ownership

| Concern | Owner |
|---|---|
| Authentication and `userId` | Host application |
| API environment and GetIt container | Host application |
| App-level routes and destinations | Host application |
| Catalog and favorites state | Feature Cubits |
| Catalog persistence and remote access | Feature data layer |
| Catalog content administration | External system, outside this feature |

## State outcomes

Presentation distinguishes initial loading, successful empty content, initial failure, refresh failure with cached content, and group/item-specific loading or failure states.
