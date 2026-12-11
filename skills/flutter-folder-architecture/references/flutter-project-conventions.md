# Flutter project conventions

This reference supports `flutter-folder-architecture`. Inspect the repository's actual tooling and package boundaries before applying these conventions.

## Tests

Where practical, mirror the relevant `lib/` structure under `test/`. This makes tests easier to locate alongside the code they cover.

```text
lib/
└── features/
    └── notes/
        ├── application/
        └── data/

test/
└── features/
    └── notes/
        ├── application/
        └── data/
```

Do not force a one-to-one mirror when a different test organization is clearer, such as shared fixtures or integration tests.

## Native platform folders

Do not modify `android/` or `ios/` as part of an ordinary Dart folder reorganization. Preserve native project configuration. Make native changes only when the requested feature, plugin, permissions, build setup, or platform integration requires them.

## Assets

Flutter assets must be declared in `pubspec.yaml` under `flutter/assets` (or through the project's established asset-generation workflow). A directory existing in the repository does not automatically make its contents available through Flutter's asset bundle.

Keep assets organized by purpose or feature where useful, and preserve any existing asset pipeline.

## Generated files

Identify the generator and its configuration before moving source files. Generated files may include database code, serialization code, dependency registration, routing, localization, or other generated outputs.

- Do not manually edit generated files.
- Preserve generator-required filenames and output locations.
- After moving or changing annotated source, run the appropriate generator when available.
- Review generated changes rather than assuming generation succeeded correctly.
- Do not treat every file with a generated-looking suffix as safe to delete.

## Localization (`l10n`)

Inspect `l10n.yaml`, ARB files, `pubspec.yaml`, and generated localization output before changing localization structure.

Preserve the configured ARB source directory, template file, output directory, class name, and generation approach. Do not manually edit generated localization files. Keep user-facing strings in the project's localization workflow rather than scattering hard-coded strings through widgets.

## Multi-package repositories

First identify the repository boundary and each Dart/Flutter package by locating its `pubspec.yaml` and workspace configuration, if present.

Organize code within the package that owns it. Do not move package-specific implementation into another package merely to create a repository-wide folder pattern. Respect package dependencies, package exports, tests, and package-level agent instructions.

## Dart package `lib/src/`

In a reusable Dart package, `lib/` contains the public library entry points and `lib/src/` conventionally contains implementation files that consumers should not import directly.

Before moving files:
- Inspect public exports in `lib/*.dart`.
- Check whether consumers import package entry points or `package_name/src/...`.
- Keep internal implementation under `lib/src/` when that is the package's established convention.
- Export only intended public APIs.
- Avoid breaking consumers by changing exports or moving public symbols without checking usages.

Do not impose `lib/src/` on an ordinary Flutter application unless there is a clear package/API boundary that benefits from it.
