import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import 'context.dart';
import 'problems.dart';

final class PersonActions {
  const PersonActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  Future<String> add(String name, {List<String> aliases = const []}) =>
      _context.change((change) async {
        final id = newId();
        await change.insert(
          _db.people,
          PeopleCompanion.insert(
            id: id,
            createdAt: change.at,
            name: await _freeName(name),
            aliases: _clean(aliases),
          ),
        );
        return id;
      });

  Future<void> edit(
    String id, {
    required String name,
    required List<String> aliases,
  }) => _context.change((change) async {
    await _find(id);
    await change.update(
      _db.people,
      id,
      PeopleCompanion(
        name: Value(await _freeName(name, except: id)),
        aliases: Value(_clean(aliases)),
      ),
    );
  });

  Future<void> archive(String id) => _setArchived(id, true);

  Future<void> unarchive(String id) => _setArchived(id, false);

  /// Only for a person who was never used.
  Future<void> delete(String id) => _context.change((change) async {
    await _find(id);
    final isUsed = await _context.isReferenced(id, {
      _db.entries: ['person_id'],
      _db.shortcuts: ['person_id'],
      _db.schedules: ['person_id'],
    });
    if (isUsed) throw const ActionRefused(ActionProblem.inUse);
    await change.delete(_db.people, id);
  });

  Future<void> _setArchived(String id, bool isArchived) =>
      _context.change((change) async {
        await _find(id);
        await change.update(
          _db.people,
          id,
          PeopleCompanion(archivedAt: Value(isArchived ? change.at : null)),
        );
      });

  Future<void> _find(String id) async =>
      (await _context.read.people.get()).find((person) => person.id == id);

  Future<String> _freeName(String name, {String? except}) async {
    final clean = cleanName(name);
    for (final person in await _context.read.people.get()) {
      if (person.id != except && isSameName(person.name, clean)) {
        throw ActionRefused(ActionProblem.nameTaken, existingId: person.id);
      }
    }
    return clean;
  }

  List<String> _clean(List<String> aliases) =>
      {for (final alias in aliases) cleanName(alias)}.toList();
}
