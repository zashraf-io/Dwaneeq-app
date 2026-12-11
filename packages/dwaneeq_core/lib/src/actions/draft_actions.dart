import '../data/database.dart';
import 'context.dart';

/// Keeps text that is typed but not saved yet. It stays on this device.
final class DraftActions {
  const DraftActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  Future<String> read(String name) async {
    final row = await (_db.select(
      _db.drafts,
    )..where((row) => row.name.equals(name))).getSingleOrNull();
    return row?.content ?? '';
  }

  /// Replaces the draft. Empty text removes it.
  Future<void> write(String name, String content) => content.isEmpty
      ? (_db.delete(_db.drafts)..where((row) => row.name.equals(name))).go()
      : _db
            .into(_db.drafts)
            .insertOnConflictUpdate(
              DraftsCompanion.insert(name: name, content: content),
            );
}
