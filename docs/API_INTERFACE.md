# API Interface

This document describes the API contract expected by **Flutter Catalog Feature** when communicating with the remote server. It covers the endpoints, HTTP methods, request parameters, expected response structures, and data schemas consumed by the remote data sources.

The documentation reflects the current implementation of `RemoteDataSource` and `Model` classes. It does not introduce endpoints or behaviors that are not implemented in the client.

## 1. API Endpoints Overview

The feature currently interacts with three main resources:

| Resource | Method | Endpoint | Description |
|---|---|---|---|
| Catalog Items | GET | `/catalog-items` | Retrieve all catalog items |
| Catalog Items | GET | `/catalog-items?groupId={groupId}` | Retrieve items belonging to a specific group |
| Catalog Items | GET | `/catalog-items/{id}` | Retrieve a catalog item by ID |
| Groups | GET | `/groups` | Retrieve all groups |
| Favorites | GET | `/favorites?userId={userId}` | Retrieve a user's favorites |
| Favorites | POST | `/favorites` | Add an item to favorites |
| Favorites | DELETE | `/favorites/{catalogItemId}?userId={userId}` | Remove an item from favorites |

## 2. Catalog Items API

### 2.1 Get All Catalog Items

**Request**

```http
GET /catalog-items
```

Retrieves all catalog items.

**Expected Response**

The client expects a JSON array containing catalog item objects.

```json
[
  {
    "id": "item-001",
    "groupId": "group-001",
    "name": "Service One",
    "shortDescription": "Short description",
    "longDescription": "Detailed description",
    "imageUrl": "https://example.com/image.jpg",
    "gallery": [
      "https://example.com/image-1.jpg",
      "https://example.com/image-2.jpg"
    ],
    "sortOrder": 0,
    "isActive": true,
    "isFeatured": false,
    "metadata": {
      "key": "value"
    },
    "createdAt": "2026-01-01T10:00:00.000Z",
    "updatedAt": "2026-01-01T10:00:00.000Z"
  }
]
```

**Client-side behavior**

- Validates that the response is a JSON array.
- Converts each item into a `CatalogItemModel`.
- Groups the retrieved items locally by `groupId`.
- Returns a `Map<String, List<CatalogItemModel>>`.
- Does not send any query parameters.

### 2.2 Get Catalog Items by Group

**Request**

```http
GET /catalog-items?groupId={groupId}
```

**Query Parameters**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `groupId` | String | Yes | Identifier of the target group |

**Expected Response**

Returns a JSON array containing the catalog items belonging to the requested group.

Each item follows the `CatalogItem` schema described in Section 5.

### 2.3 Get Catalog Item by ID

**Request**

```http
GET /catalog-items/{id}
```

**Path Parameters**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `id` | String | Yes | Catalog item identifier |

**Expected Response**

The client expects a single JSON object representing the requested catalog item, not an array.

```json
{
  "id": "item-001",
  "groupId": "group-001",
  "name": "Service One",
  "shortDescription": "Short description",
  "longDescription": "Detailed description",
  "imageUrl": "https://example.com/image.jpg",
  "gallery": [],
  "sortOrder": 0,
  "isActive": true,
  "isFeatured": false,
  "metadata": null,
  "createdAt": "2026-01-01T10:00:00.000Z",
  "updatedAt": "2026-01-01T10:00:00.000Z"
}
```

## 3. Groups API

### 3.1 Get All Groups

**Request**

```http
GET /groups
```

Retrieves all catalog groups.

**Expected Response**

The client expects a JSON array containing group objects.

```json
[
  {
    "id": "group-001",
    "name": "Group One",
    "description": "Group description",
    "imageUrl": "https://example.com/group.jpg",
    "sortOrder": 0,
    "isActive": true,
    "createdAt": "2026-01-01T10:00:00.000Z",
    "updatedAt": "2026-01-01T10:00:00.000Z"
  }
]
```

## 4. Favorites API

The Favorites API identifies each user's favorite items using `userId` and associates each favorite record with a catalog item through `catalogItemId`.

### 4.1 Get User Favorites

**Request**

```http
GET /favorites?userId={userId}
```

**Query Parameters**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `userId` | String | Yes | Identifier of the user |

**Expected Response**

The client expects a JSON array of favorite objects.

```json
[
  {
    "id": "favorite-001",
    "userId": "user-001",
    "catalogItemId": "item-001",
    "createdAt": "2026-01-01T10:00:00.000Z",
    "updatedAt": "2026-01-01T10:00:00.000Z"
  }
]
```

### 4.2 Add Favorite

**Request**

```http
POST /favorites
Content-Type: application/json
```

**Request Body**

```json
{
  "userId": "user-001",
  "catalogItemId": "item-001"
}
```

**Expected Behavior**

- Accepts the user identifier and catalog item identifier.
- Creates a favorite record associated with the specified user and item.
- The client does not inspect or parse the response body.

### 4.3 Remove Favorite

**Request**

```http
DELETE /favorites/{catalogItemId}?userId={userId}
```

**Path Parameters**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `catalogItemId` | String | Yes | Identifier of the catalog item |

**Query Parameters**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `userId` | String | Yes | Identifier of the user |

**Expected Behavior**

Removes the favorite record associated with the specified user and catalog item.

The client waits for the request to complete but does not inspect or parse the response body.

## 5. Data Schemas

The following schemas describe the fields consumed by the client when parsing server responses.

### 5.1 CatalogItem

| Field | Type | Nullable | Description |
|---|---|---|---|
| `id` | String | No | Unique catalog item identifier |
| `groupId` | String | No | Identifier of the associated group |
| `name` | String | No | Catalog item name |
| `shortDescription` | String | Yes | Short description |
| `longDescription` | String | Yes | Detailed description |
| `imageUrl` | String | Yes | Main image URL |
| `gallery` | List<String> | No | Collection of image URLs |
| `sortOrder` | int | No | Display ordering value |
| `isActive` | bool | No | Indicates whether the item is active |
| `isFeatured` | bool | No | Indicates whether the item is featured |
| `metadata` | Map<String, dynamic> | Yes | Additional item-specific data |
| `createdAt` | DateTime | Yes | Creation timestamp |
| `updatedAt` | DateTime | Yes | Last update timestamp |

### 5.2 Group

| Field | Type | Nullable | Description |
|---|---|---|---|
| `id` | String | No | Unique group identifier |
| `name` | String | No | Group name |
| `description` | String | Yes | Group description |
| `imageUrl` | String | Yes | Group image URL |
| `sortOrder` | int | No | Display ordering value |
| `isActive` | bool | No | Indicates whether the group is active |
| `createdAt` | DateTime | Yes | Creation timestamp |
| `updatedAt` | DateTime | Yes | Last update timestamp |

### 5.3 Favorite

| Field | Type | Nullable | Description |
|---|---|---|---|
| `id` | String | No | Unique favorite record identifier |
| `userId` | String | No | Identifier of the associated user |
| `catalogItemId` | String | No | Identifier of the associated catalog item |
| `createdAt` | DateTime | Yes | Creation timestamp |
| `updatedAt` | DateTime | Yes | Last update timestamp |

## 6. Response Format Requirements

Based on the current parsing implementation, the server responses must follow these structures:

- Collection endpoints (`/catalog-items`, `/groups`, and `/favorites`) must return a JSON array directly.
- The single-item endpoint (`/catalog-items/{id}`) must return a JSON object directly.
- Fields should use the types documented above; nullable fields may contain `null`.
- Date fields should be ISO 8601 strings. Missing or unparseable nullable timestamps become `null`.
- `gallery` must be an array of strings.
- `metadata` must be a JSON object or `null`.

The models apply defaults when keys are absent: string identifiers/names become empty strings; `sortOrder` becomes `0`; `isActive` becomes `true`; `isFeatured` becomes `false`; and `gallery` becomes an empty list. Missing or non-object `metadata` becomes `null`. These client defaults are not a substitute for valid server data. Values with incompatible JSON types may cause a cast error.

The current implementation does not support wrapped response structures such as:

```json
{
  "data": [],
  "message": "Success"
}
```

The server should therefore return the expected data structure directly unless the client's parsing logic is updated.

## 7. Error Handling

Remote data sources catch `DioException` and delegate error conversion to `DioExceptionHandler`.

They also validate response structures and throw `FormatException` when the received data does not match the expected format.

Examples include:

- Returning an object instead of an array for a collection request.
- Returning a non-object value when retrieving a single catalog item.
- Returning a collection item that is not a JSON object.

**Implementation limitation:** The current client does not define a standardized server error response schema or an explicit list of accepted HTTP status codes. These details are therefore not specified in this contract.

## 8. Implementation Boundaries

The following aspects are not defined by the reviewed remote data source and model implementations.

| Area | Current Implementation |
|---|---|
| Base URL | Configured externally through `Dio` |
| Authentication | Not specified in the reviewed files |
| Authorization Headers | Not specified in the reviewed files |
| Pagination | Not implemented in current requests |
| Search | No search endpoint or query parameter is defined |
| Sorting Parameters | No sorting parameters are sent |
| Group Filtering | Supported through `groupId` |
| Favorites Filtering | Supported through `userId` |
| Response Envelope | Not supported by current response parsing |
| Favorite Creation Response | Response body is not inspected |
| Favorite Deletion Response | Response body is not inspected |

## 9. Contract Summary

The current remote API integration relies on three primary resources:

- **Groups:** Retrieves catalog groups.
- **Catalog Items:** Retrieves all items, filters items by group, and retrieves individual items by ID.
- **Favorites:** Retrieves a user's favorites, adds an item to favorites, and removes an item from favorites.

This document represents the API contract expected by the current Flutter implementation. Any changes to endpoints, request parameters, response structures, or data fields should be reflected in the corresponding `RemoteDataSource` and `Model` implementations.

## Implementation references

- [Catalog item remote data source](../lib/features/catalog/data/datasources/remote/catalog_item_remote_data_source.dart)
- [Group remote data source](../lib/features/catalog/data/datasources/remote/group_remote_data_source.dart)
- [Favorite remote data source](../lib/features/catalog/data/datasources/remote/favorite_remote_data_source.dart)
- [Catalog item model](../lib/features/catalog/data/models/catalog_item_model.dart)
- [Group model](../lib/features/catalog/data/models/group_model.dart)
- [Favorite model](../lib/features/catalog/data/models/favorite_model.dart)
