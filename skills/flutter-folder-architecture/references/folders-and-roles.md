# Common folders and class roles

These names are conventions, not universal rules. If the project gives a
folder or term a different meaning, follow the project.

## Contents

1. [Root folders](#root-folders)
2. [Class roles](#class-roles)

## Root folders

### `config/`

Application setup and configuration: values or objects that decide how
the app is configured or initialized.

May contain:

- Environment and flavor configuration.
- API base URL and timeouts.
- Router configuration.
- Theme configuration.
- Localization setup.
- Feature flags or build configuration.

`config/` is not a miscellaneous constants folder. A value being
`static const` does not make it configuration.

| Example | Where it belongs |
| --- | --- |
| API base URL | Configuration |
| Minimum password length | Authentication rule or validation constant |
| Date formatting function | Utility |
| Dio client implementation | Networking infrastructure (`core/`) |
| User repository | A feature's data layer |

Keep secrets out of source-controlled configuration. Use the project's
existing approach (`--dart-define`, `--dart-define-from-file`, `.env`
loaded at build time, a secrets service).

### `core/`

Foundational capabilities that are app-wide and not owned by any one
business feature.

May contain:

- Network client infrastructure.
- Logging.
- Error and result types.
- Connectivity monitoring.
- Device capability integrations (platform channels, permissions).
- Shared low-level abstractions.

Do not put feature-specific business rules in `core/` just because
several files use them. `core/` is for code that is truly foundational.

### `shared/`

Reusable components used by several features.

May contain:

- Shared widgets.
- Common dialogs and bottom sheets.
- Reusable form fields.
- Other cross-feature UI.

Do not move code into `shared/` after a single use. If shared code grows
into a substantial independent capability, consider a clearer module or
its own package.

### `utils/`

Small, general-purpose helpers that do not belong to a feature or a more
specific `core/` module.

May contain:

- `String` and `DateTime` extensions.
- Formatting helpers.
- Generic collection helpers.

Not a dumping ground. Prefer names that describe the responsibility, and
keep feature-specific helpers in their feature.

### `features/`

Business capabilities such as authentication, payments, messaging,
profile, or search. Used when the architecture is feature-first or
hybrid.

## Class roles

A project may name these differently or combine some of them.

| Role | Meaning |
| --- | --- |
| Presentation | Widgets, navigation, and UI state |
| Business logic / domain | App rules, policies, and workflows |
| Data | Retrieving, persisting, mapping, and coordinating data |
| Repository | App-facing abstraction for accessing data |
| Data source | Talks to one specific source, such as an API or a database |
| Service | Overloaded term: an object that provides a capability or runs an operation |
| Utility | General-purpose helper |

### Repository

Gives the rest of the app one way to access some data. It can coordinate
remote and local sources, caching, mapping, and synchronization.

Do not automatically add a repository, a service, and a data source for
every endpoint. Use only the abstractions the responsibility justifies.

### Data source

Performs source-specific operations: an HTTP call with `dio` or `http`, a
query against `sqflite`, `drift`, `hive`, `isar`, or `shared_preferences`.
A project may split remote and local data sources, or not need explicit
data-source classes at all.

### Service

"Service" means different things; decide by what the class does.

| Example | Responsibility |
| --- | --- |
| `LocationService` wrapping GPS APIs | Infrastructure (`core/`) |
| `NotificationService` wrapping push or local notifications | Infrastructure (`core/`) |
| `TransferPricingService` holding pricing rules | Business/domain |
| `TransferService` coordinating a transfer workflow | Application/business |

Do not create a service and a use case that run the same workflow.

### Use cases

A use case is one distinct app action or workflow, such as transferring
money or buying airtime. A separate class or folder for it is optional.

Create one when it gives a real boundary: isolating a complex workflow,
sharing it between several entry points, or making it testable on its
own. Do not create one per repository method or just to add a layer.

### State managers (BLoC, Cubit, Riverpod notifiers, ChangeNotifier, GetX controllers)

They coordinate presentation state and user-driven events. They should
not act as repositories or hold large business workflows. Keep them
focused, but do not extract every line into another abstraction.
