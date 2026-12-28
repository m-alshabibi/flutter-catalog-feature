# Contributing to Flutter Catalog Feature

Thank you for your interest in contributing to Flutter Catalog Feature!

Contributions are welcome, whether they involve fixing bugs, improving existing functionality, enhancing documentation, or proposing meaningful improvements.

Before getting started, please take a moment to review the guidelines below.

## Getting Started

1. Fork the repository.
2. Clone your fork:

   ```bash
   git clone https://github.com/m-alshabibi/flutter-catalog-feature.git
   ```

3. Navigate to the project directory:

   ```bash
   cd flutter-catalog-feature
   ```

4. Install dependencies:

   ```bash
   flutter pub get
   ```

5. Review the project structure and existing documentation before making changes.

## Development Guidelines

To maintain consistency and code quality, please follow these principles:

- Follow Dart and Flutter official style guidelines.
- Maintain the existing Clean Architecture boundaries.
- Keep business logic independent of presentation and data sources.
- Respect the Offline-First approach when working with data operations.
- Follow existing naming conventions and coding patterns.
- Avoid unnecessary dependencies and unrelated changes.
- Keep implementations focused and maintainable.

## Branching Strategy

Create a separate branch for each contribution.

Use descriptive branch names with the following prefixes:

| Prefix | Purpose |
|---|---|
| `feature/` | New features |
| `fix/` | Bug fixes |
| `refactor/` | Code refactoring |
| `docs/` | Documentation changes |
| `test/` | Test-related changes |

Example:

```bash
git checkout -b feature/improve-favorites
```

## Commit Messages

Use clear and descriptive commit messages.

Follow the Conventional Commits format:

```text
type(scope): description
```

Examples:

```text
feat(favorites): add local favorite caching
fix(catalog): handle empty group responses
refactor(data): simplify repository implementation
docs(readme): update integration instructions
test(favorites): add repository unit tests
```

## Testing and Code Quality

Before submitting your changes:

- Run the formatter:

  ```bash
  dart format .
  ```

- Run static analysis:

  ```bash
  flutter analyze
  ```

- Run the test suite:

  ```bash
  flutter test
  ```

- Add or update tests for new functionality and bug fixes.
- Ensure existing tests pass without introducing regressions.

## Pull Requests

When your changes are ready:

1. Push your branch to your fork.
2. Open a Pull Request against the repository's `main` branch.
3. Provide a clear title and description explaining:
   - What was changed.
   - Why the change was needed.
   - How it was tested.
4. Reference any related issues when applicable.

Please keep Pull Requests focused on a single concern and avoid combining unrelated changes.

All contributions are subject to review before being merged.

## Reporting Issues

If you discover a bug or have an improvement in mind:

- Search existing issues before opening a new one.
- Provide a clear description of the problem or suggestion.
- Include reproduction steps when reporting bugs.
- Provide relevant logs or screenshots when helpful.

For significant architectural changes or new features, please open an issue for discussion before starting implementation.

## Questions and Discussions

If you have questions or want to discuss a proposed contribution, feel free to open a GitHub Discussion or an issue.

Thank you for helping improve Flutter Catalog Feature!
