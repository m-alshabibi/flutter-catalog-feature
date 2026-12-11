# Flutter Catalog Feature example

This directory is a small host application that demonstrates how to integrate
the reusable catalog feature package. It is not a complete catalog product.

## Prerequisites

- Flutter and Dart compatible with the package SDK constraints.
- A catalog API that implements the remote endpoint contract described in
  [the data-layer documentation](../docs/data-layer.md).

## Run

From the repository root:

```bash
cd example
flutter pub get
flutter run
```

The example supports environment configuration through Dart define values:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8000 \
  --dart-define=DEMO_USER_ID=demo-user-1
```

To run on Chrome:

```bash
flutter run -d chrome
```

For Web builds, verify that `sqlite3.wasm` and `drift_worker.js` are available
from the Web asset root and that their paths match `DriftWebOptions` in
`AppDatabase`.

## Validate

Run package checks from the repository root:

```bash
flutter analyze
flutter test
```

Then run the example checks:

```bash
cd example
flutter analyze
flutter test
```

The example test suite includes a known validation concern: a pending timer
has been observed after the widget tree is disposed. Do not report the example
tests as passing until they run cleanly on a current Flutter SDK.

## Integration

The example initializes dependencies in `lib/main.dart`, supplies a stable
`userId`, and wraps `MaterialApp` with `CatalogFeature`. It also delegates
group and item navigation to the host application's `DemoApp`.

See [the integration guide](../docs/integration-guide.md) for the complete
host integration contract.
