---
name: flutter-folder-architecture
description: Choose, understand, preserve, and organize the folder architecture of a Flutter/Dart project. Use when starting a Flutter app, inspecting an existing Flutter codebase, adding screens, features, blocs/providers, repositories, or services, or deciding where Dart code belongs under lib/. Supports layer-first, feature-first, feature-first with layered internals, and existing conventions (Clean Architecture, MVVM, etc.) without forcing any one of them.
metadata:
  version: "1.0.0"
---

# Flutter Folder Architecture

Organize a Flutter project's files according to the architecture that fits
the project and its existing conventions.

The goal is not to maximize folders or layers. The goal is to make
responsibilities clear, keep related code discoverable, control
dependencies, and keep the codebase easy to maintain.

**Never assume a project is layer-first or feature-first.** An existing
Flutter project may use Clean Architecture, MVVM, MVC, vertical slices, a
hybrid, or its own structure.

## Step 0: Check for a recorded decision

Before anything else, look for a recorded architecture decision in the
project's agent instructions file (`AGENTS.md`, `CLAUDE.md`,
`.cursor/rules`, `GEMINI.md`, or similar) or in `ARCHITECTURE.md`. If one
exists, follow it and skip the questions below.

## Step 1: New project or existing project?

### A. New project

If `lib/` has no meaningful structure yet (for example only the template
`main.dart`):

1. Briefly inspect `pubspec.yaml` (state management, DI, routing, code
   generation packages) and any starter-template conventions.
2. **Trivial projects skip the question.** For a prototype, a demo, or an
   app with only a few screens, keep `lib/` flat or near-flat, tell the
   user that is what you are doing, and move on.
3. Otherwise, ask the user **one concise question** before creating the
   main structure. Offer these choices in plain language:
   - **Layer-first:** group files by technical responsibility across the
     app (`presentation/`, `data/`, ...).
   - **Feature-first:** group files by business capability; keep each
     feature's files together.
   - **Feature-first with layered internals:** group by feature, then
     split each feature into presentation, business logic/domain, and
     data.
   - **Something else:** the user names an approach or gives an example.
4. Do not silently pick an approach because it is familiar. If the user
   is unsure, explain the trade-offs briefly and recommend one based on
   the app's size, expected growth, team, and feature boundaries.
5. **If you cannot ask** (non-interactive run, CI, batch task), pick the
   best fit, state which one and why, and record it (see Step 3).
6. Once chosen, propose the top-level structure and explain where the
   main responsibilities will live. Do not create empty folders without a
   current need.

### B. Existing project

If `lib/` already contains code:

1. **Inspect before proposing.** Look at the directory tree and
   representative files: `main.dart` and app bootstrap, imports, DI setup
   (`get_it`, `injectable`, Riverpod providers, `MultiBlocProvider`,
   etc.), routing (`go_router`, `auto_route`, Navigator), state
   management, repositories, data sources, services, and `test/`.
2. Identify the architecture actually present. Do not infer it from one
   folder name.
3. Name it as a known pattern only when the evidence supports that.
   Otherwise describe it neutrally as the project's convention.
4. Summarize the observed structure and the evidence in a few lines.
5. Keep using the existing architecture. Do not ask the user to choose an
   approach if the project already has a coherent one.
6. Do not rename, move, or reorganize files to match this skill's
   examples.
7. If the structure is inconsistent, point out the inconsistency and
   recommend the smallest useful improvement. Ask before any broad
   migration.
8. If the project is too large to inspect fully, inspect representative
   areas and say what remains uncertain.

## Step 2: Adding or changing code

Before creating a file:

1. Show the proposed location before creating a large set of files.
2. Decide where it goes with the decision guide below.
3. Follow the project's existing naming and placement conventions
   (`snake_case.dart` file names, existing suffixes like `_page`,
   `_screen`, `_view`, `_bloc`, `_cubit`, `_notifier`, `_repository`).
4. Prefer extending an existing module over creating a new folder or
   abstraction.
5. Keep dependencies flowing in the direction the architecture
   establishes.
6. Do not move unrelated code or refactor opportunistically.

If the right location is ambiguous, look at similar code first. Ask the
user only when the ambiguity materially affects the architecture.

### Decision guide: where does this file go?

Ask in order:

1. **Does the project already have a convention for this kind of file?**
   Follow it, unless there is a concrete reason not to. Stop here.
2. **Feature-first or hybrid projects:**
   1. Does it belong to one business capability? Put it in that feature
      (in the right internal layer, for hybrid).
   2. Otherwise continue with step 4.
3. **Layer-first projects:**
   1. Pick the technical layer first (`presentation/`, `business_logic/`,
      `data/`, ...).
   2. Inside the layer, group by feature subfolder once the layer grows
      (for example `presentation/pages/payments/`).
4. **Not owned by one feature:**
   - Foundational, app-wide infrastructure (network client, logging,
     error types, connectivity)? → `core/`.
   - Reusable widget or cross-feature UI? → `shared/`.
   - App setup or environment behavior (router, theme, env, flavors)? →
     `config/`.
   - Small general-purpose helper (extension, formatter)? → a narrowly
     named place in `utils/`.

### Tests

Follow the project's existing test layout. If there is none, mirror the
`lib/` structure under `test/` (`lib/features/auth/data/auth_repository.dart`
→ `test/features/auth/data/auth_repository_test.dart`). Integration tests go
in `integration_test/`.

### Flutter-specific placement

- Leave platform folders (`android/`, `ios/`, `web/`, `macos/`,
  `windows/`, `linux/`) alone; architecture decisions apply to `lib/`.
- Images, fonts, and other assets live in a root `assets/` folder (or the
  project's existing one) and must be declared in `pubspec.yaml`.
- Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`,
  `*.mocks.dart`) stay next to their source file. Never edit or move them
  by hand; regenerate with `build_runner`.
- Localization follows the project's `l10n.yaml` / ARB setup; do not
  invent a parallel one.
- In a multi-package repo (Pub workspaces, Melos, `packages/`), first
  decide which package owns the code, then apply this guide inside that
  package's `lib/`. Private implementation goes in `lib/src/`.

## Step 3: Record the decision

Once an architecture is chosen (new project) or identified (existing
project), record it so neither you nor another agent asks again:

- Add a short "Folder architecture" section to the project's existing
  agent instructions file (`AGENTS.md`, `CLAUDE.md`, etc.) or
  `ARCHITECTURE.md`: the pattern, the top-level folders and what each is
  for, and any project-specific rules.
- If no such file exists, offer to create `AGENTS.md` with that section.
- Keep it to a few lines. Update it if the architecture deliberately
  changes.

## Rules

- Prefer the simplest structure that makes responsibilities clear.
- Introduce no folder, layer, or abstraction without a current reason.
  Do not create folders just because an example has them.
- Do not create pass-through classes (a repository, a use case, and a
  service that all just forward the same call).
- Do not add a use-case layer by default.
- Do not force every feature to have identical folders.
- Avoid dumping grounds such as `misc/`, `helpers/`, `managers/`, or an
  oversized `utils/`.
- Extract shared code only on real reuse or a clearly shared
  responsibility, not speculatively.
- Presentation code (widgets, blocs, notifiers) does not call HTTP or the
  database directly.
- Business rules do not depend on Flutter widgets or `BuildContext`.
- Avoid circular dependencies between features. `core/` and `shared/`
  never import feature code.
- Wire dependency injection at the app's composition root, not inside
  features.
- If the project uses Clean Architecture, MVVM, or another pattern, apply
  that pattern's own dependency rules and terminology.
- Make structural migrations deliberate, incremental, and approved by the
  user.

## References

Read these when you need more detail:

- [references/patterns.md](references/patterns.md): the three main
  patterns with example `lib/` trees, when to use each, and pitfalls.
  Read when choosing or explaining an architecture.
- [references/folders-and-roles.md](references/folders-and-roles.md):
  what `config/`, `core/`, `shared/`, `utils/`, and `features/` mean, and
  how to tell repositories, data sources, services, use cases, and state
  managers apart. Read when unsure where a specific class belongs.

**Guiding principle:** organize by responsibility, respect the project's
chosen architecture, and introduce no layer or folder without a reason.
