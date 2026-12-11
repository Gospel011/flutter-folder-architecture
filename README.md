# Flutter Folder Architecture skills

[Agent Skills](https://agentskills.io) that help coding agents organize
Flutter/Dart projects:

- **`flutter-folder-architecture`**: choose, understand, preserve, and
  organize the folder architecture of Flutter projects.
- **`dart-enums`**: design, store, send, and parse Dart enums safely, with
  separate display, local, and API values.

It works with any agent that supports Agent Skills: Claude Code, Codex,
Cursor, OpenCode, Gemini CLI, GitHub Copilot, Windsurf, Cline, and others.

## What `flutter-folder-architecture` does

- **New projects:** asks, in one message, which architecture
  (layer-first, feature-first, hybrid, or your own), state management, and
  navigation you want. If you leave it to the agent, it uses hybrid,
  Riverpod, and `go_router`. Trivial projects skip the questions.
- **Existing projects:** inspects `lib/`, identifies the architecture that
  is actually there, and keeps following it. It does not reorganize your
  code to match its examples.
- **Works with your pattern:** MVVM, MVC, Clean Architecture or your own
  pattern sit inside whichever folder layout you choose. It keeps the
  pattern's own names (`view_models/`, `controllers/`, `domain/`) and rules.
- **New code:** decides where each file belongs (feature, `core/`,
  `shared/`, `config/`, `utils/`) and mirrors it under `test/`.
- **Remembers the decision:** writes a short "Folder architecture" section
  into `AGENTS.md`, `CLAUDE.md`, or similar, so the next session doesn't
  ask again.
- **Organizes inside features:** `screens/`, `widgets/`, `dialogs/` and
  `sheets/` in presentation; `models/`, `repositories/` and local/remote
  `data_sources/` in data; enums, extensions and mixins with the feature
  that owns them. Files are split by responsibility, with ~500 lines as a
  soft limit.
- **Backend not ready?** Builds the app against a fake remote data source
  behind the same contract as the real API, swapped in one place.
- **Keeps dependencies clean:** `core/` and `shared/` never depend on
  features, the app shell and router live outside features, and when two
  features depend on each other it works out which one owns the workflow
  and breaks the cycle there. A bundled script
  (`scripts/check_feature_cycles.dart`, needs only the Dart SDK) finds
  feature cycles so the agent can check before it finishes.
- **Avoids over-engineering:** no empty folders, no pass-through
  repository/service/use-case chains, no DDD layers or extra DI packages
  unless the project needs them.

## What `dart-enums` does

- Chooses between a normal enum and an enhanced enum, and doesn't make
  every enum enhanced.
- Keeps `displayName`, `localName`, and `remoteName` as separate contracts,
  and never stores `.index` or relies on `.name`.
- Converts at the data boundary with `fromLocalName` / `fromRemoteName`
  factory constructors.
- Handles unknown and legacy values deliberately instead of silently
  falling back to the first value.
- Works for any Dart code, not only Flutter.

## Install

Install both skills:

```bash
npx skills add Gospel011/flutter-folder-architecture --skill "*"
```

Choose which skills to install:

```bash
npx skills add Gospel011/flutter-folder-architecture
```

The repo contains two skills, so this asks which ones to install. Nothing is
selected at first: press space to pick a skill, or choose "Select all" at the
top of the list.

Install only one:

```bash
npx skills add Gospel011/flutter-folder-architecture --skill flutter-folder-architecture
npx skills add Gospel011/flutter-folder-architecture --skill dart-enums
```

Install only to specific agents (works with any of the commands above):

```bash
npx skills add Gospel011/flutter-folder-architecture -a claude-code -a cursor
```

Install globally, for every project:

```bash
npx skills add Gospel011/flutter-folder-architecture -g
```

## Usage

Nothing to invoke. The agent loads each skill when the task calls for it.
For example:

- "Set up the folder structure for a new Flutter app."
- "Add a payments feature with a bloc and a repository."
- "Where should this `LocationService` go?"
- "Add a `status` enum to the order model and store it in the database."

## Contents

```text
skills/flutter-folder-architecture/
├── SKILL.md                              # Workflow, patterns, layer and folder rules, dependency cycles
├── scripts/
│   └── check_feature_cycles.dart         # Reports feature cycles and core/shared → feature imports
└── references/
    ├── state-management.md               # State holders, providers, DI vs state management
    ├── database-organization.md          # Central schema (e.g. Drift) and the core/ exception
    ├── remote-data-sources.md            # Fake vs API data sources behind one contract
    └── flutter-project-conventions.md    # Tests, assets, generated files, l10n, multi-package repos

skills/dart-enums/
└── SKILL.md                              # Enum design, representations, parsing, unknown values, l10n
```
