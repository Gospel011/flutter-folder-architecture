# Flutter Folder Architecture skill

An [Agent Skill](https://agentskills.io) that helps coding agents choose,
understand, preserve, and organize the folder architecture of Flutter/Dart
projects.

It works with any agent that supports Agent Skills: Claude Code, Codex,
Cursor, OpenCode, Gemini CLI, GitHub Copilot, Windsurf, Cline, and others.

## What it does

- **New projects:** asks, in one message, which architecture
  (layer-first, feature-first, hybrid, or your own), state management, and
  navigation you want. If you leave it to the agent, it uses hybrid,
  Riverpod, and `go_router`. Trivial projects skip the questions.
- **Existing projects:** inspects `lib/`, identifies the architecture that
  is actually there, and keeps following it. It does not reorganize your
  code to match its examples.
- **New code:** decides where each file belongs (feature, `core/`,
  `shared/`, `config/`, `utils/`) and mirrors it under `test/`.
- **Remembers the decision:** writes a short "Folder architecture" section
  into `AGENTS.md`, `CLAUDE.md`, or similar, so the next session doesn't
  ask again.
- **Keeps dependencies clean:** `core/` and `shared/` never depend on
  features, and when two features depend on each other it works out which
  one owns the workflow and breaks the cycle there.
- **Avoids over-engineering:** no empty folders, no pass-through
  repository/service/use-case chains, no DDD layers or extra DI packages
  unless the project needs them.

## Install

```bash
npx skills add Gospel011/flutter-folder-architecture
```

Install only to specific agents:

```bash
npx skills add Gospel011/flutter-folder-architecture -a claude-code -a cursor
```

Install globally (available in every project):

```bash
npx skills add Gospel011/flutter-folder-architecture -g
```

## Usage

Nothing to invoke. The agent loads the skill when you start a Flutter
project, add a feature or screen, or ask where some code should go. For
example:

- "Set up the folder structure for a new Flutter app."
- "Add a payments feature with a bloc and a repository."
- "Where should this `LocationService` go?"

## Contents

```text
skills/flutter-folder-architecture/
├── SKILL.md                              # Workflow, patterns, layer and folder rules, dependency cycles
└── references/
    ├── state-management.md               # State holders, providers, DI vs state management
    ├── database-organization.md          # Central schema (e.g. Drift) and the core/ exception
    └── flutter-project-conventions.md    # Tests, assets, generated files, l10n, multi-package repos
```
