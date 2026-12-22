import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// The phone's own data: the outbox of commands waiting to reach v2.
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.deleteTable('outbox_commands');
      }
    },
  );
}
