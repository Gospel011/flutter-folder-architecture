# Flutter Folder Architecture skill

An [Agent Skill](https://agentskills.io) that helps coding agents choose,
understand, preserve, and organize the folder architecture of Flutter/Dart
projects.

It works with any agent that supports Agent Skills: Claude Code, Codex,
Cursor, OpenCode, Gemini CLI, GitHub Copilot, Windsurf, Cline, and others.

## What it does

- **New projects:** asks you once which structure you want (layer-first,
  feature-first, feature-first with layered internals, or your own),
  instead of picking one silently. Small prototypes stay flat.
- **Existing projects:** inspects `lib/`, identifies the architecture that
  is actually there, and keeps following it. It does not reorganize your
  code to match its examples.
- **New code:** decides where each file belongs (feature, `core/`,
  `shared/`, `config/`, `utils/`) and mirrors it under `test/`.
- **Remembers the decision:** writes a short "Folder architecture" section
  into `AGENTS.md`, `CLAUDE.md`, or similar, so the next session doesn't
  ask again.
- **Avoids over-engineering:** no empty folders, no pass-through
  repository/service/use-case chains, no layers without a reason.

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
├── SKILL.md                      # Workflow, decision guide, rules
└── references/
    ├── patterns.md               # The three patterns with lib/ trees
    └── folders-and-roles.md      # config/core/shared/utils; repository vs service vs use case
```
