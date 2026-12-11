# Database versions

Each file is the structure of one released version of the local database. The tests use them to check that every old version can be upgraded.

After changing a table in `lib/src/data/tables.dart`, run these in `packages/dwaneeq_core`:

1. Raise `LocalDatabase.currentVersion` and write the migration.
2. `dart run build_runner build`
3. `dart run drift_dev schema dump lib/src/data/database.dart drift_schemas/`
4. `dart run drift_dev schema generate drift_schemas/ test/generated/`
5. `dart format lib test`

Never change the file of a version that was released.
