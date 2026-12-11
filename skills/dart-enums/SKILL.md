---
name: dart-enums
description: Designs, serializes, and parses Dart enums safely. Use when adding or changing an enum, choosing between a normal and an enhanced enum, giving enum values display labels, storing enums in a local database, sending or receiving enum values through an API, mapping unknown or legacy values, localizing enum labels, or replacing magic strings and integers with an enum. Applies to Flutter and any other Dart code.
metadata:
  version: "1.0.0"
---

# Dart Enums

Model fixed sets of values with enums, and keep their user-facing labels, local storage values, and API values as separate, stable contracts.

Follow the project's existing enum conventions when they already handle these concerns. Apply this guidance to new enums and to enums that cross a persistence or API boundary.

## Choosing an enum

Use an enum for a fixed, finite set of related values. Do not use strings or integers as substitutes when a value is conceptually one of a known set.

Use a normal enum when values only need distinct identifiers:

```dart
enum RequestStatus {
  pending,
  approved,
  rejected,
}
```

Use an enhanced enum when one or more values need associated data or behavior, such as display labels, stable serialization identifiers, or properties and methods derived from each value. Do not make every enum enhanced automatically.

```dart
enum NoteSort {
  updated(
    displayName: 'Last edited',
    localName: 'last_edited',
    remoteName: 'updated_at',
  ),
  created(
    displayName: 'Date created',
    localName: 'date_created',
    remoteName: 'created_at',
  ),
  title(
    displayName: 'Title',
    localName: 'title',
    remoteName: 'title',
  );

  const NoteSort({
    required this.displayName,
    required this.localName,
    required this.remoteName,
  });

  final String displayName;
  final String localName;
  final String remoteName;

  factory NoteSort.fromLocalName(String? value) {
    return values.firstWhere(
      (item) => item.localName == value,
      orElse: () => NoteSort.updated,
    );
  }

  factory NoteSort.fromRemoteName(String? value) {
    return values.firstWhere(
      (item) => item.remoteName == value,
      orElse: () => NoteSort.updated,
    );
  }
}
```

Prefer named factory constructors such as `fromLocalName` and `fromRemoteName` when converting an external representation into one of the enum's predefined values. An enum factory constructor must return one of the enum's fixed, declared instances; it cannot create a new enum value at runtime.

Use static methods instead for utility lookups that do not resolve an instance of that enum or that return another type.

Use `values.firstWhere` for a single-value lookup with an explicit `orElse` or other deliberate failure behavior. This performs the lookup directly. Use `values.where` when the intention is to obtain multiple matching values; do not filter to an iterable and then obscure the fact that only one result is expected.

## Keep enum representations separate

Treat these as separate contracts:

- `displayName`: a human-readable UI label. It is not a database or API identifier.
- `localName`: a stable identifier stored in local persistence. Keep it stable even if the Dart enum constant is renamed or reordered.
- `remoteName`: the identifier expected by the backend/API contract. Match the agreed remote representation.

Do not assume `localName` and `remoteName` must be identical. They may share a value when both contracts intentionally use the same identifier, but keep them separate when local storage and the backend define their representations independently.

Only add `localName` when the enum is persisted locally. Only add `remoteName` when the enum crosses a remote/API boundary. Use `displayName` or equivalent presentation behavior when a human-readable label is needed.

When writing values:
- Persist `enumValue.localName` to the local database.
- Send `enumValue.remoteName` when the API contract expects that representation.
- Use `enumValue.displayName` for a non-localized user-facing label.

When reading values:
- Use `fromLocalName` for local persistence values.
- Use `fromRemoteName` for values received from the API.
- Perform conversion at the relevant data boundary, such as a database mapper, serializer, model conversion, or API request mapper.

Never persist `enum.index`. Reordering enum values changes their indexes. Avoid `.name` as a permanent database or API contract because renaming the Dart enum constant changes `.name`.

## Handle unknown values deliberately

Do not add `unknown` to every enum automatically.

- Add an `unknown` value when unrecognized input is a legitimate state the application can represent safely, particularly when a server may introduce values before the app is updated.
- Otherwise return a nullable result, a typed parsing failure, or use a semantically safe default.
- Do not silently map an unrecognized server value to an unrelated valid state.
- If an unknown remote value may need to be logged, diagnosed, or sent back unchanged, preserve its original raw string separately. Mapping it to `unknown` alone loses that identifier.
- For legacy local values, use a migration or an explicit backward-compatible mapping where needed.

A fallback such as `NoteSort.updated` is reasonable only when it is a safe default for that specific concept. Do not default every failed lookup to the first enum value.

## Localization

A constant `displayName` field is suitable for labels that do not need localization. If the app supports localization, do not hardcode one language's text in the enum. Use a localization-aware getter or method that receives the localization object, or keep the enum-to-localized-label mapping in the presentation layer.

## Where enum files go

Give each meaningful enum its own file, owned by the feature or module whose concept it represents. Do not declare an enum inside a repository, provider, screen, or unrelated implementation file merely because that is where it is first needed. For an enum owned by a third-party package, use an extension or mapping utility rather than attempting to modify the package's enum.

In Flutter projects that use the `flutter-folder-architecture` skill, follow its "Feature-owned enums, extensions, and mixins" section for exact folder placement.
