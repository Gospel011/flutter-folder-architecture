# Remote data sources and app-first development

This reference supports `flutter-folder-architecture`. Use it when a feature's backend is not ready, or when a remote data source needs interchangeable implementations.

When the backend is not ready, allow the application to be developed against a fake remote data source that can later be replaced by the real API implementation.

Define a focused contract for the remote operations the feature needs, then provide interchangeable implementations:

```text
data/
├── data_sources/
│   └── remote/
│       ├── notes_remote_data_source.dart
│       ├── api_notes_remote_data_source.dart
│       └── fake_notes_remote_data_source.dart
└── repositories/
    └── notes_repository.dart
```

```dart
abstract interface class NotesRemoteDataSource {
  Future<List<NoteDto>> getNotes();
  Future<NoteDto> getNote(String id);
  Future<void> createNote(NoteDto note);
}
```

The API implementation and fake implementation both implement the same contract. The repository depends on that contract rather than directly depending on either concrete implementation. Select the implementation through the project's existing dependency-provisioning or composition mechanism.

```text
                 NotesRepository
                        |
              NotesRemoteDataSource
                        |
              ┌─────────┴─────────┐
              |                   |
      API implementation   Fake implementation
```

When the backend becomes available, switch the registered implementation. Presentation and application code should not need to know whether the data came from the fake or the real API.

A useful fake should model the behaviors the feature needs to handle, not merely return one static list. Where relevant, support successful responses, empty states, realistic or configurable latency, deterministic failures, pagination, create/update/delete behavior, and the data states required by the UI.

Keep fake data realistic and consistent with the expected API DTOs and contract. Do not invent backend fields or behavior as if they were confirmed. If the API contract is not known, make assumptions explicit and keep the fake contract small enough to adapt.

Terminology:
- A fake is a working substitute implementation used to exercise application behavior.
- A mock is commonly a test double used to verify interactions and expected calls.

For app-first development, a fake implementation is usually more useful than a mock. Mocks may still be appropriate in focused unit tests.

Do not add a remote data-source interface and multiple implementations when there is no meaningful need for substitution or when the project is a trivial prototype. Use the smallest seam that makes swapping implementations practical.
