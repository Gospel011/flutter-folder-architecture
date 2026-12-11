---
name: flutter-folder-architecture
description: Organizes and reviews Flutter folder structures, project architecture, feature-first, layer-first and hybrid architectures, Flutter feature folders, project scaffolding, and architecture refactoring. Use when creating a Flutter project, adding or moving features, deciding where Dart files belong, reviewing folder structure, or resolving architectural dependency boundaries.
metadata:
  version: "2.0.0"
---

# Flutter Folder Architecture

## Purpose

Help the agent make deliberate, maintainable folder-organization decisions in Flutter projects. Prefer clear ownership, discoverability, and low coupling over matching a predefined tree.

Keep guidance package-agnostic: explain responsibilities and boundaries first. Treat package-specific APIs, folder names, and file suffixes as conventions to inspect or examples, not universal architectural rules.

## 1. Start by understanding the project

### Read project instructions first

Before planning or changing structure, inspect applicable agent instructions, including:
- `AGENTS.md`
- `CLAUDE.md`
- Other repository- or directory-level instruction files used by the project's coding agent

Follow the most specific applicable instructions. Check parent directories as well as the project root when relevant.

### Existing projects

Inspect enough of the project to understand its actual architecture:
- Repository and package layout, including `pubspec.yaml` files.
- The `lib/` tree and relevant `test/` tree.
- Imports and dependency direction.
- State-management, dependency-provisioning, and navigation approaches.
- Naming conventions and comparable existing features.
- Code-generation and localization setup.
- Existing architecture decisions documented in project instructions or documentation.

Do not classify a project from folder names alone. Preserve established conventions unless the user requests a change or there is a concrete problem to solve. Fit new functionality into the architecture already in use. Do not migrate the project to this skill's defaults merely for consistency.

### New projects

Do not ask questions whose answers are already known. For a project where architectural choices materially affect the structure, ask the relevant questions together in one message, up to these three:
1. Which architecture: layer-first, feature-first, hybrid, or another specified approach?
2. Which state-management approach?
3. Which navigation approach?

Skip questions for trivial projects where the choices do not materially affect the initial structure. Use sensible defaults when the user delegates or is unavailable:
- Hybrid architecture.
- Riverpod for state management.
- `go_router` for navigation.

These are defaults, not requirements. Explicit user choices take precedence.

### Record decisions

After architecture choices are made, record the decisions once in the most appropriate existing project instruction or architecture document. Prefer updating an existing `AGENTS.md`, `CLAUDE.md`, or architecture document rather than creating competing sources of truth. If no suitable record exists, create a concise root `AGENTS.md` when appropriate for the repository and its workflow.

Record only decisions that will guide future work: chosen architecture, layer responsibilities, state-management and navigation choices, dependency rules, and important project-specific exceptions. Do not duplicate this entire skill into the project.

## 2. Choose an architecture

Do not assume one approach is universally correct.

### Layer-first

Top-level folders represent technical responsibilities; features are grouped within those layers.

```text
lib/
├── presentation/
│   ├── notes/
│   └── settings/
├── business_logic/
│   ├── notes/
│   └── settings/
└── data/
    ├── models/
    ├── repositories/
    └── api_client.dart
```

Use when the project or team organizes primarily by technical layer. Follow the project's own layer names and conventions.

### Feature-first

Top-level folders represent business features. Each feature organizes its contents according to its own needs. It does not require every feature to have the same technical subfolders.

```text
lib/
├── notes/
│   ├── note_editor_screen.dart
│   └── notes_repository.dart
├── settings/
│   └── settings_screen.dart
└── shared/
```

### Hybrid (recommended default)

Top-level folders represent features, with technical layers inside a feature when those boundaries improve clarity.

```text
lib/
├── core/
├── shared/
├── features/
│   ├── notes/
│   │   ├── presentation/
│   │   ├── application/
│   │   └── data/
│   └── settings/
└── config/
```

These examples illustrate the patterns. Adapt names and internal organization to the project rather than treating the trees as templates.

## 3. Hybrid architecture rules

### Create folders only when needed

Create feature folders, layers, and subfolders only when they have content that benefits from the grouping. Do not create empty folders to satisfy a template. Avoid deep nesting and one-file folders unless they establish a useful boundary.

A small feature may have only `presentation/`. A larger feature may introduce groupings by screen, workflow, or sub-area when that improves navigation.

### Layer responsibilities

Use the following responsibilities as guidance. Preserve established terminology when it communicates the same boundaries.

- `presentation/`: screens, pages, feature-specific widgets, UI composition, and presentation helpers.
- `application/`: application orchestration and state holders, including providers, controllers, BLoCs, Cubits, or equivalents. State holders belong here by default, including state that represents UI filters, search queries, or selections. Use `presentation/` for state that is strictly local to one widget or screen and never consumed elsewhere, if that separation fits the project's conventions. Application services and meaningful use cases may also live here.
- `data/`: repositories and their implementations, data sources, persistence/network implementations, serialization, and data models.

Do not use `application/` as a miscellaneous dumping ground. Do not introduce use cases automatically; add one only when it creates a meaningful boundary rather than duplicating or forwarding an existing service operation.

Use `models/` by default. Introduce `entities/` or a separate `domain/` structure only when the project explicitly adopts DDD or the user requests that separation. Do not add DDD abstractions merely because a popular template contains them.

### Provider and dependency declaration placement

Place a provider or dependency declaration alongside the responsibility of the dependency it exposes, not in a folder chosen solely because of the provisioning mechanism. For example, a repository and its provider declaration can live in `data/`; an application service and its provider can live in `application/`.

The declaration may share a file with its implementation or live separately, depending on clarity and project conventions. Do not move a class to another layer merely because it is exposed through a provider. Use package-specific naming and folder conventions only when they match the actual library and project.

For state-holder placement, the difference between state management and dependency provisioning, and package naming conventions, see [references/state-management.md](references/state-management.md).

## 4. Shared application areas

### `core/`

Keep `core/` strict: it contains foundational, feature-independent technical infrastructure used across the application. Examples include generic networking, storage infrastructure, connectivity monitoring, device capabilities, logging, and app-wide error infrastructure.

The test is whether the capability makes sense without a particular business feature:
- Generic connectivity monitoring can belong in `core/`.
- A `LocationService` or `NotificationService` that wraps a device or platform API can belong in `core/`.
- A business-specific transfer operation belongs in its feature, whether it is called `TransferService`, `TransferPricingService`, or a use case. Judge a class by what it does, not by its `Service` suffix.
- Generic file-system access may belong in `core/`; attachment-specific behavior belongs in the attachments feature.

`core/` must not depend on feature implementations. Do not put feature repositories, application services, business workflows, or ordinary feature-specific models there.

**Narrow database-schema exception:** centralized database infrastructure may need to register schema belonging to multiple features. Database declarations, table definitions, registered DAOs, and generated database code may therefore live in `core/database/` when that is the architecture's chosen central database boundary. This does not permit feature implementations or business workflows in `core/`. See [references/database-organization.md](references/database-organization.md).

### `shared/`

Use `shared/` for code that is both reused across multiple parts of the application and independent of feature-specific business concepts. Examples include generic UI primitives, reusable layout components, generic formatters, and application-wide types with no feature owner.

Reuse alone is insufficient. A `NoteCard` remains owned by notes even if several notes screens use it; a generic `AppButton` may belong in `shared/`. `shared/` must not depend on feature implementations.

### `utils/`

`utils/` is optional. Create it only for genuinely general-purpose utilities that have no clearer home. Prefer placing code with the responsibility it supports. Do not use `utils/` as a dumping ground.

### `config/`

Use `config/` for application-wide configuration and composition values that configure how the app is built or presented, such as environment configuration, theme setup, routing configuration, or app-level feature flags, depending on the project.

Keep the boundary clear:
- Configuration describes values or setup choices.
- `core/` implements reusable technical infrastructure.
- Feature folders own feature-specific behavior and rules.

Do not place runtime business workflows in `config/`. Do not create it if the project has a clearer established location for configuration.

## 5. Feature dependencies

Direct feature imports are allowed and are the default when a feature needs a specific class or capability from another feature. Do not introduce interfaces, contracts, coordinators, or barrel files automatically.

Keep dependencies intentional. Avoid importing broad implementation details when a smaller dependency is sufficient. A feature may expose a public entry point when its size or complexity makes a stable public API useful, but do not create one for every feature.

### When two features form a dependency cycle

Do not stop at saying that cycles are forbidden. Trace why each direction exists, then break the cycle at the responsibility boundary:

1. Identify the exact symbols and operations causing each import direction.
2. Decide which feature owns the business workflow and the data relationship.
3. Remove reverse knowledge that is not essential. Move orchestration to the owning feature when appropriate.
4. If both features genuinely need a common capability, extract only that capability into an appropriately owned shared contract or core abstraction, or introduce a coordinator at the application/composition level when justified.
5. Re-check imports and ensure the resulting dependency graph has no cycle.

Example: if notes imports an attachment service to add files, but attachments imports the notes repository to save attachment-to-note relationships, make notes own the association and workflow. The attachment feature should provide attachment storage/operations without needing to know about the notes repository. Notes can call the attachment capability and then persist the relationship. Do not move note-specific behavior into `core/` or `shared/` just to break the cycle.

## 6. Flutter-specific project conventions

Follow the repository's actual setup. Detailed guidance is in [references/flutter-project-conventions.md](references/flutter-project-conventions.md).

- Keep tests organized to mirror the relevant `lib/` structure where practical.
- Do not modify `android/` or `ios/` merely as part of a Dart folder reorganization. Change native projects only when the requested functionality requires it.
- Declare Flutter assets in `pubspec.yaml`; do not assume a folder is bundled just because it exists.
- Respect code generators and their configured output locations. Do not manually edit generated files.
- Respect Flutter localization setup, including `l10n.yaml`, ARB files, and generated localization code.
- In multi-package repositories, identify package boundaries and organize code within the correct package.
- For Dart packages, understand the public API and `lib/src/` convention before moving files or changing exports.

## 7. General rules and workflow

When adding a feature or changing structure:

1. Read applicable project instructions.
2. Inspect the existing structure and comparable code.
3. Identify ownership, responsibilities, and dependencies.
4. Choose the smallest structure that communicates those responsibilities.
5. Create only the layers and folders actually needed.
6. Follow the project's existing state-management, dependency-provisioning, navigation, naming, and generation conventions.
7. Check dependency direction and test for cycles.
8. Update the project's architecture decision record when a durable decision changes.
9. Run relevant formatting, analysis, tests, and code generation checks when appropriate.
10. Briefly explain non-obvious placement decisions.

Before broad reorganization of an existing project, describe the current structure and problem, show the proposed structure, identify affected files and imports, and explain test/build/code-generation implications. Obtain user approval before broad or disruptive changes.

Never reorganize a project merely to make it resemble an example in this skill.
