# State management and dependency provisioning

This reference supports `flutter-folder-architecture`. Inspect the project's dependencies and code before applying any package-specific convention.

## State management

State management and dependency injection/dependency provisioning are distinct responsibilities, but a project does not necessarily need separate packages for them.

A state-management library may also provide mechanisms to create, expose, scope, or manage the lifecycle of dependencies. For example, `flutter_bloc` includes `BlocProvider` and `RepositoryProvider`. That does not make state management and dependency provisioning the same concept; it means one library can support both responsibilities.

Do not introduce a dedicated dependency-injection package automatically. First inspect how the project creates, exposes, and manages dependencies. Add a separate solution only when the existing approach is insufficient or the project has a clear need for it.

Keep the concepts distinct even when one library handles both. Do not assume BLoC requires GetIt, or that Riverpod, Provider, GetX, or another package must be paired with a particular DI package.

## Placement

State holders belong in `application/` by default, including feature state such as search queries, filters, selections, and other state consumed by multiple widgets or screens. State that is strictly local to one widget or screen may remain in `presentation/` when that is consistent with the project.

Place dependency/provider declarations according to the responsibility of the dependency they expose:
- Repository implementation and its provider: generally `data/`.
- Application service and its provider: generally `application/`.
- State holder: generally `application/` by default.
- State that is truly local to one widget or screen: may remain in `presentation/`.

A declaration can share a file with its implementation or be separate. Follow the project's conventions and keep related code discoverable.

## Package conventions

Examples of common conventions, not universal rules:
- Riverpod projects often use `providers/` and names such as `_provider.dart` or `_providers.dart`.
- BLoC projects often group BLoCs and may separate event and state declarations when useful.
- Cubit projects may group Cubits separately.
- GetX projects commonly use controllers and bindings.
- Provider, MobX, Redux, Signals, and other approaches have their own patterns.

Do not apply these conventions unless the project actually uses the relevant package. Inspect existing code and current package documentation when a detail is uncertain. Avoid creating folders solely to match a package convention when the project has a clear, consistent alternative.
