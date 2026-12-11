# Flutter architecture patterns

These trees are illustrations, not required folder sets. Adapt names and
layers to the project. Folder names like `blocs/` stand for whatever the
project's state management uses (`cubits/`, `providers/`, `notifiers/`,
`controllers/`, `view_models/`).

## Contents

1. [Layer-first](#1-layer-first)
2. [Feature-first](#2-feature-first)
3. [Feature-first with layered internals (hybrid)](#3-feature-first-with-layered-internals-hybrid)
4. [Choosing between them](#choosing-between-them)

## 1. Layer-first

**Organizing question:** what technical responsibility does this file
have?

Files with the same responsibility are grouped together across the app,
so one feature's code is spread over several top-level folders.

```text
lib/
├── config/
│   ├── app_config.dart
│   ├── router/
│   └── theme/
│
├── presentation/
│   ├── pages/
│   ├── widgets/
│   └── blocs/
│
├── business_logic/
│   ├── services/
│   └── ...
│
├── data/
│   ├── repositories/
│   ├── data_sources/
│   └── models/
│
├── core/
│   ├── network/
│   └── services/
│
├── utils/
│   ├── extensions/
│   └── formatters/
│
└── main.dart
```

**Characteristics**

- Top-level folders represent technical responsibilities.
- Files for one feature live in different folders.
- It is easy to find all files of one type.
- Feature boundaries get harder to see as the app grows.

**Use when**

- The app is small or fairly uniform.
- The team prefers organizing by technical role.
- Features are tightly related and do not need strong isolation.
- It is already the project's convention.

**Be careful**

- Avoid huge global folders (`widgets/`, `services/`, `repositories/`)
  holding hundreds of unrelated files.
- Add feature subfolders inside a layer when it grows, for example
  `presentation/pages/payments/`.
- Do not let the folder structure imply dependency rules the code does
  not follow.

## 2. Feature-first

**Organizing question:** which business capability does this code belong
to?

Files are grouped by feature. A feature holds its UI, state management,
and data access together. Feature-first does not require internal layers.

```text
lib/
├── features/
│   ├── authentication/
│   │   ├── login_page.dart
│   │   ├── login_bloc.dart
│   │   ├── auth_repository.dart
│   │   └── auth_service.dart
│   │
│   ├── payments/
│   │   ├── payment_page.dart
│   │   ├── payment_bloc.dart
│   │   ├── payment_repository.dart
│   │   └── payment_service.dart
│   │
│   └── profile/
│       └── ...
│
├── core/
├── shared/
└── main.dart
```

**Characteristics**

- Feature folders represent business capabilities.
- Related code stays close together.
- Features are easier to understand, test, and change independently.
- Internal organization is flexible; files need not be split into
  `presentation/`, `business_logic/`, and `data/`.

**Use when**

- The app has distinct business capabilities.
- Features are expected to evolve independently.
- Developers usually work on one feature at a time.

**Be careful**

- Do not make every small widget or helper its own feature.
- Avoid circular dependencies between features.
- Extract to `shared/` or `core/` only on real reuse or a clear app-wide
  capability.

## 3. Feature-first with layered internals (hybrid)

**Organizing question:** which feature does this belong to, and what
responsibility does it have inside that feature?

The top level groups by feature; inside each feature, files are split by
technical responsibility.

```text
lib/
├── config/
│   ├── app_config.dart
│   ├── router/
│   └── theme/
│
├── core/
│   ├── network/
│   ├── services/
│   └── utilities/
│
├── features/
│   ├── authentication/
│   │   ├── presentation/
│   │   │   ├── pages/
│   │   │   ├── widgets/
│   │   │   └── blocs/
│   │   ├── business_logic/
│   │   │   └── services/
│   │   └── data/
│   │       ├── repositories/
│   │       ├── data_sources/
│   │       └── models/
│   │
│   └── payments/
│       ├── presentation/
│       │   ├── pages/
│       │   ├── widgets/
│       │   └── blocs/
│       ├── business_logic/
│       │   └── services/
│       └── data/
│           ├── repositories/
│           ├── data_sources/
│           └── models/
│
├── shared/
│   ├── widgets/
│   └── components/
│
└── main.dart
```

**Characteristics**

- The feature level answers "which business capability owns this?"
- The inner layers answer "what technical responsibility does this have?"
- Feature code stays together while responsibilities stay visible.
- More folders and navigation overhead than flat feature-first.

**Use when**

- The app has several substantial features.
- Each feature has real presentation, business logic, and data
  responsibilities.
- Both feature independence and internal separation are useful.

**Be careful**

- Do not create every layer in every feature by default. A small feature
  may need only a page and a repository.
- Add a folder when it has files to hold or a clear architectural
  purpose.
- This folder arrangement is not Clean Architecture. Clean Architecture
  is about dependency direction and boundaries, not folder names.

## Choosing between them

| Situation | Usually fits |
| --- | --- |
| Prototype or a few screens | Flat `lib/` or light layer-first |
| Small, uniform app; team thinks in layers | Layer-first |
| Distinct features, mostly simple each | Feature-first |
| Several large features with real data and domain logic | Hybrid |
| Existing project | Whatever is already there |

When recommending, mention the expected growth: a structure that is
slightly too simple is cheaper to grow out of than one that is too
elaborate from day one.
