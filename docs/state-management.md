# State management

## Approach

The feature uses Cubit from `flutter_bloc` with handwritten Dart state classes and `copyWith` methods. It does not use generated state or equality packages for this implementation.

![Cubit state model](diagrams/cubit-state-model.svg)

The diagram summarizes shared load flags. Refresh-failure reporting varies by controller: `FavoritesCubit` records a refresh failure while retaining favorites; `CatalogCubit` retains cached groups/items without setting a failure when refresh fails with local data. State fields remain the implementation source of truth.

## Shared loading state

Load-oriented states extend `BaseLoadState` with:

| Field | Meaning |
|---|---|
| `hasLoaded` | Usable content has loaded successfully |
| `isLoading` | An initial load is in progress |
| `isRefreshing` | A refresh is in progress while existing content may remain |
| `failure` | The current load or refresh failure, if present |

## Controllers

| Controller | Responsibility |
|---|---|
| `CatalogCubit` | Loads groups and independently loads/refreshes items for loaded groups |
| `FavoritesCubit` | Loads and mutates favorites for one `userId` |
| `CatalogItemDetailsCubit` | Loads details for one `itemId` |

### CatalogCubit

`CatalogCubit` stores the groups and a `catalogByGroupId` map. Each group entry uses `GroupCatalogState` so one group's load, refresh, items, and failure state can remain independent.

It prevents duplicate requests for the same group and refreshes loaded groups sequentially.

### FavoritesCubit

`FavoritesCubit` is scoped to `userId` and stores:

- `favoriteItems`: resolved catalog items.
- `favoriteItemIds`: items currently marked as favorites.
- `updatingItemIds`: items with an in-progress add/remove operation.

Favorite mutations mark only the affected item as updating and prevent concurrent duplicate mutations for that item. The repository updates local persistence first; successful add operations re-read resolved favorite items.

### CatalogItemDetailsCubit

`CatalogItemDetailsCubit` accepts `itemId` and loads the item once. It supports retry after a failed initial load. Its lifecycle is attached to the details page.

## Provider scope

`CatalogFeature` provides `CatalogCubit` and `FavoritesCubit` with the supplied `GetIt` container and `userId`.

`CatalogItemDetailsPage` creates `CatalogItemDetailsCubit` locally with a parameterized factory. Do not place item-specific details state into the shared feature provider unless the lifecycle design changes.

## Widget subscriptions

Widgets should consume only the state needed for their presentation. `FavoriteButton` uses `BlocSelector` to rebuild only when an item's favorite/updating values change.

Reusable presentation components include loading, empty, error, and combined `AppStateView` widgets.

## State rules

- Update state with immutable values and `copyWith`.
- Keep repository and use-case calls outside widgets.
- Separate initial loading from refreshing existing content.
- Track item-level mutations by identifier.
- Retain usable cached content during refresh failures where applicable.
- Dispose controllers and managed resources through the owning widget/provider lifecycle.
