---
name: flutter-folder-architecture
description: Organizes and reviews Flutter folder structures, project architecture, feature-first, layer-first and hybrid architectures, Flutter feature folders, project scaffolding, and architecture refactoring. Use when creating a Flutter project, adding or moving features, deciding where Dart files belong, reviewing folder structure, resolving architectural dependency boundaries, organizing presentation (screens, widgets, dialogs, sheets) and data layers (repositories, local/remote data sources), placing enums, extensions, and mixins, or building against a fake remote data source before the backend is ready.
metadata:
  version: "2.3.0"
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
1. Which architecture: layer-first, feature-first, hybrid, or another specified approach? Include any architectural pattern the user wants, such as MVVM, MVC, or Clean Architecture.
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
├── app/          # app shell and composition (optional; see "App shell and composition")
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

### Folder layout vs architectural pattern

The folder layout (layer-first, feature-first, hybrid) decides where files live. The architectural pattern (MVVM, MVC, MVI, Clean Architecture, or a project-specific pattern) decides how the code inside those files is designed and how its parts interact. They are separate choices: any of these patterns can live in any of these layouts.

When the project or user uses a named pattern:
- Keep the pattern's own terminology and folder names, such as `view_models/`, `controllers/`, `views/`, or `domain/`. Do not rename them to this skill's layer names.
- Apply the pattern's own rules for how its parts depend on each other, in addition to this skill's boundary rules (`core/` and `shared/` never depend on features; no feature cycles).
- If the pattern is not clear from the code or the project instructions, ask rather than assume one.

When starting fresh with a named pattern in a hybrid layout, a reasonable mapping is:
- **MVVM:** views in `presentation/`; view models in `application/` as state holders (or `presentation/view_models/` if the project prefers keeping them beside their views); models and repositories in `data/`.
- **MVC:** views in `presentation/`; controllers in `application/`; models and repositories in `data/`.
- **Clean Architecture:** add a `domain/` layer for entities, repository contracts, and use cases, with `data/` implementing those contracts and `domain/` depending on nothing outside itself. Add it only because the project adopts Clean Architecture, not by default.

Record the chosen pattern alongside the folder layout when recording decisions.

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

### Organize the data layer by responsibility

When the data layer has enough files to benefit from grouping, use a structure such as:

```text
data/
├── models/
├── repositories/
└── data_sources/
    ├── local/
    └── remote/
```

- `models/`: data models and DTOs used by the data layer.
- `repositories/`: repository implementations that coordinate data access and expose the operations needed by the application.
- `data_sources/local/`: concrete local data access, such as database, filesystem, and cache implementations.
- `data_sources/remote/`: concrete remote data access, such as API-backed data sources.

Do not put every class directly in `data/` once the layer has enough files to justify these groupings. Do not create empty folders or extra nesting for a small feature.

Do not create `data/services/` as a default folder. The term `service` is too broad to establish a useful responsibility. Prefer `application/services/` for application workflows, `data_sources/local/` or `data_sources/remote/` for concrete data access, and `repositories/` for coordinating data sources. Use `data/services/` only when the project has a clear category of data-layer services that does not fit more specific locations.

### Provider and dependency declaration placement

Place a provider or dependency declaration alongside the responsibility of the dependency it exposes, not in a folder chosen solely because of the provisioning mechanism. For example, a repository and its provider declaration can live in `data/`; an application service and its provider can live in `application/`.

When a feature has enough declarations to justify grouping, use folders such as:
- `application/providers/` for application state holders and application-level dependency declarations, including application service providers.
- Keep a repository provider beside the repository in `data/repositories/`, or group data-layer provider declarations in `data/providers/` when there are enough to justify that folder.
- Keep widget-local state in `presentation/`.

Do not move every provider into `application/providers/` merely for consistency. A provider is a declaration mechanism; its placement follows the responsibility it exposes.

The declaration may share a file with its implementation or live separately, depending on clarity and project conventions. Do not move a class to another layer merely because it is exposed through a provider. Use package-specific naming and folder conventions only when they match the actual library and project.

For state-holder placement, the difference between state management and dependency provisioning, and package naming conventions, see [references/state-management.md](references/state-management.md).

### Organize `presentation/`

Use folders that describe the role of the UI code. A practical starting point is:

```text
presentation/
├── screens/
├── widgets/
├── dialogs/
└── sheets/
```

- `screens/`: route destinations and full pages. Use either `screens/` or `pages/`; choose one convention and use it consistently.
- `widgets/`: reusable feature-owned widgets and screen-specific widget compositions.
- `dialogs/`: dialog UI when there are enough dialogs to justify a folder.
- `sheets/`: bottom-sheet UI when there are enough sheets to justify a folder.
- `styles/`: optional presentation styling definitions when there are enough related styles or overrides to group.
- `actions/`: optional functions that run a UI flow on behalf of widgets, such as confirming with the user, calling an application service, then showing a snackbar or navigating. Business rules stay in `application/`; `actions/` only sequences UI steps around them.

Do not create every folder in advance. Add a folder when it improves discoverability. A small feature may keep a few related files directly in `presentation/`.

Use `widgets/` as the general Flutter UI grouping. Do not create both `components/` and `widgets/` as overlapping catch-all folders. If a project already has a clear distinction, preserve it and follow its documented meaning.

Classify a file by what it does, not only by its name. A widget registered as a route destination belongs in `screens/` even if its name contains `Menu`, `Dialog`, or another UI term. A reusable menu or dialog that is not a route destination belongs with the relevant widget/dialog grouping.

Organize larger widget groups inside `widgets/` by screen or workflow when that makes related code easier to find:

```text
widgets/
├── note_card.dart
├── home/
│   ├── search_field.dart
│   └── empty_state.dart
└── note_editor/
    ├── title_field.dart
    ├── body_field.dart
    └── toolbar.dart
```

### One widget per file vs multiple widgets per file

Prefer extracting meaningful widgets into separate files. This is the default, not an absolute rule.

Extract a widget when it has a distinct responsibility, makes its parent screen easier to understand, is reused, or is likely to be modified or tested independently.

Keep small widgets together when they are tightly coupled, only meaningful as a group, and separating them would make navigation harder. Private helper widgets may remain beside the screen that owns them when they are genuinely local and small.

Use approximately 500 lines as a soft upper guideline, not a hard threshold. A file can need splitting well before 500 lines if it contains multiple independent responsibilities; a cohesive file slightly above 500 lines is not automatically wrong. Prefer responsibility and readability over line count.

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

**Central registries:** the same reasoning applies to any registry whose job is to list every feature, such as a sync engine's list of record collections or a dependency-injection composition root. Such a registry may name feature-owned identifiers in one place. Keep it to names and wiring; feature behavior stays in the features. The route table is the same kind of registry, but it lives in `config/` or the app composition layer (see "App shell and composition" below), not in `core/`.

### `shared/`

Use `shared/` for code that is both reused across multiple parts of the application and independent of feature-specific business concepts. Examples include generic UI primitives, reusable layout components, generic formatters, and application-wide types with no feature owner.

Reuse alone is insufficient. A `NoteCard` remains owned by notes even if several notes screens use it; a generic `AppButton` may belong in `shared/`. `shared/` must not depend on feature implementations.

**Business concepts used by several features:** a business concept (a category list, a status, a unit of measure) that two features both use is still a business concept, so `shared/` is not its default home. Decide in this order:
1. If one feature clearly owns the concept, keep it there and let the other feature import it, as long as that does not create a cycle.
2. If the features are equal users of the concept and neither owns it, give it a small, explicitly named home for that concept, such as `features/catalog/` or `lib/domain/supplies/`, rather than a generic `shared/models/` folder.
3. Put it in `shared/` only when it carries no business meaning, such as a generic `Money` value type or a date range.

Record the choice in the project's instructions so the next feature follows it.

### `utils/`

`utils/` is optional. Create it only for genuinely general-purpose utilities that have no clearer home. Prefer placing code with the responsibility it supports. Do not use `utils/` as a dumping ground.

### `config/`

Use `config/` for application-wide configuration and composition values that configure how the app is built or presented, such as environment configuration, theme setup, routing configuration, or app-level feature flags, depending on the project.

Keep the boundary clear:
- Configuration describes values or setup choices.
- `core/` implements reusable technical infrastructure.
- Feature folders own feature-specific behavior and rules.

Do not place runtime business workflows in `config/`. Do not create it if the project has a clearer established location for configuration.

### App shell and composition

The app shell (bottom navigation, tab scaffold, shared top bar, global banners) and the router are app composition, not a feature. They are the one place allowed to know about every feature, so features must never import them.

- Put the shell in an app-level location such as `lib/app/` (for example `lib/app/shell/`), next to `app.dart`, or beside the router in `config/`, following the project's convention. Do not create `features/shell/`.
- Features expose what the shell needs: screens, a badge-count provider, an icon. The shell imports those; nothing in a feature imports the shell.
- When a feature screen needs shell chrome, such as common top-bar actions, the shell or router passes it in (a builder, a widget parameter, or a scaffold the shell provides). The screen does not import the shell to fetch it.
- Cross-cutting indicators shown everywhere, such as sync or offline status, belong to `core/` (the state) and `shared/` (a generic widget), so the shell can show them without depending on a feature.

## 5. Feature-owned enums, extensions, and mixins

### Enums

Use an enum for a fixed, finite set of related values. Do not use strings or integers as substitutes when a value is conceptually one of a known set. Never persist `enum.index`, and avoid `.name` as a permanent database or API contract.

For designing an enum's values, labels, stored and API representations, parsing, and unknown values, use the `dart-enums` skill from the same repository when it is installed. This section covers only where enum files go.

#### Enum ownership and files

Give each meaningful enum its own file by default. Group feature-owned enums in a feature-level `enums/` folder when they are used across layers or represent concepts owned by the feature. Do not declare an enum inside a repository, provider, screen, or unrelated implementation file merely because that is where it is first needed.

Place an enum according to who owns its meaning:
- A feature-wide concept used across layers belongs with that feature, commonly in its `enums/` folder.
- A data-format or persistence-only value may live in the relevant data-layer area if it is not part of the feature's broader model.
- A presentation-only value may live under `presentation/` when it is strictly a UI implementation detail.
- A truly app-wide, feature-independent enum belongs in an appropriate `core/` or `shared/` location.

Do not create a global `utils/enums/` dumping ground for feature-specific values. Do not move an enum to `shared/` merely because another feature imports it. Reconsider ownership only when the concept is genuinely common.

For an enum owned by a third-party package, use an extension or mapping utility rather than attempting to modify the package's enum.

### Extensions

Use extensions to add cohesive, reusable functionality to an existing type. Do not create an extension merely to avoid a simple helper function or to hide unrelated logic.

Group related extensions in an `extensions/` folder when there are enough to justify it. Name files according to the extended type or responsibility, and keep feature-specific extensions with their owning feature. Avoid a global collection of unrelated extensions.

### Mixins

Use mixins when genuine reusable behavior needs to be shared across multiple classes and a mixin is a suitable Dart abstraction. Do not use them as a substitute for ordinary composition, services, or inheritance decisions.

Give each meaningful mixin its own file by default. Group mixins in a feature-level `mixins/` folder when there are enough to justify the folder. Keep mixins with the feature or layer that owns the behavior; avoid a global dumping ground.

Create `enums/`, `extensions/`, and `mixins/` folders only when they improve discoverability. Do not create empty folders or move code solely to satisfy a template.

## 6. Feature dependencies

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

Example of a two-way workflow: inventory offers "add low-stock item to the shopping list", and shopping offers "mark as purchased and restock inventory". If each feature's service calls the other's, the features form a cycle. Choose one of these:
- **One feature owns both directions.** For example, shopping depends on inventory: shopping's service restocks inventory when an item is purchased, and inventory's "add to shopping list" button is provided by shopping (shopping supplies the action, inventory's screen receives it as a callback or widget parameter).
- **An application-level coordinator owns the workflow.** Put a small `restock_coordinator.dart` (or similar) outside both features, in the app composition layer, that depends on both feature services. Neither feature imports the other.
Do not resolve it by moving shopping or inventory models into `shared/`.

### Check for cycles before finishing

Run the bundled checker from the project root after adding or moving features, and before reporting the work as done:

```bash
dart run <this skill's folder>/scripts/check_feature_cycles.dart
```

It needs only the Dart SDK. It lists every group of features that depend on each other in a cycle, with the imports that create each link, and any imports from `core/` or `shared/` into features. It exits with code 1 when it finds either. Use `--features <dir>` when features are not under `lib/features` (for example `--features lib` for a feature-first app), and `--foundation <dirs>` to change which folders must not import features.

Fix every cycle the change introduced. If cycles already existed before your change, report them to the user rather than refactoring unrelated features without approval.

## 7. Remote data sources and app-first development

When the backend is not ready, develop the app against a fake remote data source that implements the same focused contract as the future API data source. The repository depends on that contract, the implementation is chosen in the project's dependency-provisioning or composition setup, and presentation and application code never know which one is active.

Prefer a realistic fake over a mock for this purpose. Do not invent backend fields or behavior as if they were confirmed. Do not add the contract and multiple implementations for a trivial prototype or when no substitution is needed.

For the file layout, the contract example, what a useful fake should model, and fakes vs mocks, see [references/remote-data-sources.md](references/remote-data-sources.md).

## 8. Flutter-specific project conventions

Follow the repository's actual setup. Detailed guidance is in [references/flutter-project-conventions.md](references/flutter-project-conventions.md).

- Keep tests organized to mirror the relevant `lib/` structure where practical.
- Do not modify `android/` or `ios/` merely as part of a Dart folder reorganization. Change native projects only when the requested functionality requires it.
- Declare Flutter assets in `pubspec.yaml`; do not assume a folder is bundled just because it exists.
- Respect code generators and their configured output locations. Do not manually edit generated files.
- Respect Flutter localization setup, including `l10n.yaml`, ARB files, and generated localization code.
- In multi-package repositories, identify package boundaries and organize code within the correct package.
- For Dart packages, understand the public API and `lib/src/` convention before moving files or changing exports.

## 9. General rules and workflow

When adding a feature or changing structure:

1. Read applicable project instructions.
2. Inspect the existing structure and comparable code.
3. Identify ownership, responsibilities, and dependencies.
4. Choose the smallest structure that communicates those responsibilities.
5. Create only the layers and folders actually needed.
6. Follow the project's existing state-management, dependency-provisioning, navigation, naming, and generation conventions.
7. Check dependency direction and run `scripts/check_feature_cycles.dart` (see section 6).
8. Update the project's architecture decision record when a durable decision changes.
9. Run relevant formatting, analysis, tests, and code generation checks when appropriate.
10. Briefly explain non-obvious placement decisions.

Before broad reorganization of an existing project, describe the current structure and problem, show the proposed structure, identify affected files and imports, and explain test/build/code-generation implications. Obtain user approval before broad or disruptive changes.

Never reorganize a project merely to make it resemble an example in this skill.
