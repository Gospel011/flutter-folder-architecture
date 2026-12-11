# Database organization

This reference supports `flutter-folder-architecture`. Apply the principles to the database technology actually used by the project.

## Centralized schema ownership

A centralized database object often needs to register tables and data-access components from across the application. Keeping that schema registration in a central infrastructure location can be appropriate even when individual tables represent feature-owned data.

For Drift, a possible structure is:

```text
core/
└── database/
    ├── app_database.dart
    ├── database_provider.dart
    ├── tables/
    │   ├── notes_table.dart
    │   ├── attachments_table.dart
    │   └── app_settings_table.dart
    ├── daos/
    │   ├── notes_dao.dart
    │   └── settings_dao.dart
    └── app_database.g.dart
```

## Drift guidance

- Keep each table definition in its own file when the schema has multiple tables.
- Let the central database declaration import and register tables and DAOs.
- Keep generated output beside the declaration or wherever the generator configuration expects it.
- Never manually edit generated files.
- Add DAOs when they provide a useful home for query logic; do not create one automatically for every table.
- Keep database provisioning separate when it has a distinct responsibility.
- Do not move table definitions into feature folders if doing so would make the central database depend on feature implementations.

The central schema, registered tables/DAOs, and their generated database code are a narrow exception to the rule that `core/` should not contain feature-specific code. The exception does not extend to feature repositories, application services, business workflows, or ordinary feature models.

Adapt the structure to database size and project conventions. Do not assume every project uses Drift.
