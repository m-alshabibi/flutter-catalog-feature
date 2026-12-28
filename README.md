<p align="center">
  <img
    src="docs/assets/branding/LOGO-FCF.png"
    alt="Flutter Catalog Feature"
    width="760"
  />
</p>
 
<p align="center">
  <strong>A reusable, offline-capable catalog feature for Flutter host applications.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Framework-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Architecture-Clean%20Architecture-6C63FF" />
  <img src="https://img.shields.io/badge/Offline--First-Supported-2E8B57" />
  <a href="LICENSE">
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" />
</a>
  
 
</p>



<p align="center">
  <img src="screenshots/showcase.png" alt="Flutter Catalog Feature Showcase" width="100%" />
</p>

Flutter Catalog Feature provides catalog groups, item details, and user-specific favorites. It is designed as a reusable feature module, not a standalone application. The example/ directory demonstrates integration into a host application.

## Features

- Displays catalog groups and the catalog items that belong to each group.
- Displays an item's details, including its long description and image gallery.
- Lets the host application provide the current user's identifier so favorites remain user-specific.
- Supports local persistence with Drift and remote communication through Dio.
- Uses a local-first approach so locally available catalog data and favorites can remain accessible when connectivity is unavailable.
- Exposes pages and reusable widgets while leaving app-level navigation and host-specific behavior to the integrating application.

The catalog content is managed externally. This feature does not provide an administration dashboard or content-authoring interface. It also does not implement authentication: the host application supplies the authenticated user's `userId`.

It follows Clean Architecture. The host owns authentication, app-level navigation, and host-specific actions; the feature receives the current `userId`.

## Main technologies

| Concern | Technology / approach |
|---|---|
| UI | Flutter |
| State management | `flutter_bloc` Cubit |
| Dependency injection | GetIt |
| Local database | Drift |
| HTTP client | Dio |
| Connectivity service | `connectivity_plus` via `NetworkInfo` (registered, but not used to gate requests) |
| Result and error handling | `Result<T>` and failure types |

See [Architecture](docs/architecture.md) and [Data layer](docs/data-layer.md) for implementation details.

## Run the example

From the repository root:

```bash
cd example
flutter pub get
flutter run
```

For a web run, use a browser device supported by the local Flutter installation:

```bash
flutter run -d chrome
```

The example configures the API root and demo user through Dart environment declarations. They can be overridden at run time:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8000 \
  --dart-define=DEMO_USER_ID=demo-user-1
```

The API URL must point to a reachable server compatible with the feature's [API contract](docs/API_INTERFACE.md). No production backend is included.

For web builds, make sure the Drift web worker and SQLite WebAssembly assets referenced by the project's `DriftWebOptions` are available from the web application's asset root. See [Data layer](docs/data-layer.md).

## Integrate into another Flutter application

The feature is intended to be included in an existing host application. During local development, a path dependency can be used:

```yaml
dependencies:
  flutter_catalog_feature:
    path: ../flutter-catalog-feature
```

Initialize the feature's dependencies, then place `CatalogFeature` above the host application's `MaterialApp` so its providers remain available to routes pushed by the host navigator:

```dart
final getIt = GetIt.instance;

initCatalogDependencies(
  getIt: getIt,
  baseUrl: apiBaseUrl,
);

runApp(
  CatalogFeature(
    getIt: getIt,
    userId: currentUserId,
    child: MaterialApp(
      home: CatalogPage(
        onGroupTap: openGroup,
      ),
    ),
  ),
);
```

The snippet is illustrative: `openGroup` and `currentUserId` are owned by the host application, and imports should match the package's public API. The host application also owns navigation from a group to its items, from an item to its details, and any action that should open a host-specific screen.

See the [Integration guide](docs/integration-guide.md) for setup and lifecycle guidance.

## Documentation

- [Documentation index](docs/README.md)
- [Architecture](docs/architecture.md)
- [Data layer](docs/data-layer.md)
- [API interface](docs/API_INTERFACE.md)
- [State management](docs/state-management.md)
- [Application flows](docs/application-flows.md)
- [Integration guide](docs/integration-guide.md)
- [Testing](docs/testing.md)
- [Architecture decisions](docs/architecture-decisions.md)
- [Roadmap and known limitations](docs/roadmap.md)

## License

This project is licensed under the [MIT License](LICENSE).

## Package Status

The package is currently not published on pub.dev (`publish_to: none`).

