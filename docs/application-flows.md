# Application flows

## Startup and feature scope

1. The host initializes GetIt and calls `initCatalogDependencies` with an API base URL.
2. The host obtains the current `userId` from authentication/session state.
3. The host places `CatalogFeature` above `MaterialApp`.
4. `CatalogFeature` creates `CatalogCubit` and `FavoritesCubit` and starts their initial loads.

The feature does not determine the active user or own authentication.

## Catalog browsing

`CatalogCubit.loadCatalog()` reads groups locally, emits them when available, and attempts a remote refresh.

![Catalog browse flow](diagrams/catalog-browse-flow.svg)

The host receives group selection through `CatalogPage.onGroupTap` and owns the resulting route.

## Per-group items

A group view calls `loadGroupItems(groupId)` when that group becomes relevant. The Cubit:

1. Reads the group's local items.
2. Emits local data with refreshing state when available.
3. Refreshes only that group remotely.
4. Re-reads and updates the group's independent state.

`refreshCatalog()` refreshes the group list and then refreshes loaded groups sequentially; unloaded groups remain unloaded.

## Item details

The host opens `CatalogItemDetailsPage` with the selected item's `itemId` and an `onOpenItem` callback. The details Cubit loads one item by ID.

The repository reads the local database first and fetches remotely only on a local miss. Before caching a fetched item, it verifies or refreshes the item's parent group.

## Favorites

`FavoritesCubit` is parameterized by `userId` and loads local favorite catalog items before attempting remote synchronization.

An add operation creates or updates a local favorite record, attempts pending-favorite synchronization, updates favorite IDs, and re-reads resolved favorite items. A remove operation updates local state and removes the item from the current favorite item list.

![Favorite mutation flow](diagrams/favorite-mutation-flow.svg)

This flow records pending local operations and synchronizes when refresh or mutation paths invoke the repository. It is not a lifecycle-independent background synchronization guarantee.

## Navigation and ownership

![Navigation and ownership](diagrams/navigation-and-ownership.svg)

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
