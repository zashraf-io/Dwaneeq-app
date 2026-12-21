import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../domain/models.dart';
import 'context.dart';
import 'problems.dart';

final class CategoryActions {
  const CategoryActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  /// Makes the categories that the app needs, if this device or the server
  /// does not have them yet. Where one is new, the entries that belong in it
  /// are moved into it: fees of transfers that were saved without a category.
  Future<void> ensureBuiltIn() => _context.change((change) async {
    if (await insertBuiltIn(_context, change)) {
      await _adoptTransferFees(change);
    }
  });

  Future<void> _adoptTransferFees(Change change) async {
    final entries = await _context.read.entries().get();
    final transfers = {
      for (final entry in entries)
        if (entry.kind == EntryKind.transfer && entry.groupId != null)
          entry.groupId,
    };
    for (final entry in entries) {
      if (entry.kind == EntryKind.expense &&
          entry.categoryId == null &&
          transfers.contains(entry.groupId)) {
        await change.update(
          _db.entries,
          entry.id,
          EntriesCompanion(
            categoryId: const Value(BuiltInCategory.transferFees),
          ),
        );
      }
    }
  }

  Future<String> add(String name, CategoryType type, {String? parentId}) =>
      _context.change((change) async {
        final all = await _current();
        if (BuiltInCategory.contains(parentId)) {
          throw const ActionRefused(ActionProblem.builtInCategory);
        }
        if (parentId != null) _checkParent(all, parentId, type);
        final id = newId();
        await change.insert(
          _db.categories,
          CategoriesCompanion.insert(
            id: id,
            createdAt: change.at,
            name: _freeName(all, name, type, parentId),
            type: type,
            parentId: Value(parentId),
          ),
        );
        return id;
      });

  /// Renames a category and puts it under [parentId], or at the top if null.
  Future<void> edit(
    String id, {
    required String name,
    required String? parentId,
  }) => _context.change((change) async {
    final all = await _current();
    final category = all.find((category) => category.id == id);
    _refuseBuiltIn(id);
    if (BuiltInCategory.contains(parentId)) {
      throw const ActionRefused(ActionProblem.builtInCategory);
    }
    if (parentId != null) {
      _checkParent(all, parentId, category.type);
      if (parentId == id || _childrenOf(all, id).isNotEmpty) {
        throw const ActionRefused(ActionProblem.parentNotAllowed);
      }
    }
    await change.update(
      _db.categories,
      id,
      CategoriesCompanion(
        name: Value(_freeName(all, name, category.type, parentId, except: id)),
        parentId: Value(parentId),
      ),
    );
  });

  Future<void> archive(String id) => _setArchived(id, true);

  Future<void> unarchive(String id) => _setArchived(id, false);

  /// Moves everything in [fromId], with its subcategories, to [intoId].
  Future<void> merge(String fromId, String intoId) =>
      _context.change((change) async {
        _refuseBuiltIn(fromId);
        _refuseBuiltIn(intoId);
        final all = await _current();
        final from = all.find((category) => category.id == fromId);
        final into = all.find((category) => category.id == intoId);
        final children = _childrenOf(all, fromId);
        if (fromId == intoId ||
            from.type != into.type ||
            // This also stops a category from moving into its own child, and
            // its children from ending up on a third level.
            (into.parentId != null && children.isNotEmpty)) {
          throw const ActionRefused(ActionProblem.mergeNotAllowed);
        }
        final existing = _childrenOf(all, intoId);
        for (final child in children) {
          final twin = existing
              .where((other) => isSameName(other.name, child.name))
              .firstOrNull;
          if (twin != null) {
            await _moveInto(change, child.id, twin.id);
          } else {
            await change.update(
              _db.categories,
              child.id,
              CategoriesCompanion(parentId: Value(intoId)),
            );
          }
        }
        await _moveInto(change, fromId, intoId);
      });

  /// Only for a category that was never used.
  Future<void> delete(String id) => _context.change((change) async {
    _refuseBuiltIn(id);
    final all = await _current();
    all.find((category) => category.id == id);
    final isUsed = await _context.isReferenced(id, {
      _db.entries: ['category_id'],
      _db.shortcuts: ['category_id'],
      _db.schedules: ['category_id'],
      _db.categories: ['merged_into_id'],
    });
    if (isUsed || _childrenOf(all, id).isNotEmpty) {
      throw const ActionRefused(ActionProblem.inUse);
    }
    await change.delete(_db.categories, id);
  });

  void _refuseBuiltIn(String id) {
    if (BuiltInCategory.contains(id)) {
      throw const ActionRefused(ActionProblem.builtInCategory);
    }
  }

  Future<void> _setArchived(String id, bool isArchived) =>
      _context.change((change) async {
        _refuseBuiltIn(id);
        (await _current()).find((category) => category.id == id);
        await change.update(
          _db.categories,
          id,
          CategoriesCompanion(archivedAt: Value(isArchived ? change.at : null)),
        );
      });

  Future<void> _moveInto(Change change, String fromId, String intoId) async {
    // Deleted rows keep the old id, which is followed if they are restored.
    final entries = _db.select(_db.entries)
      ..where((row) => row.categoryId.equals(fromId) & row.deletedAt.isNull());
    for (final row in await entries.get()) {
      await change.update(
        _db.entries,
        row.id,
        EntriesCompanion(categoryId: Value(intoId)),
      );
    }
    final shortcuts = _db.select(_db.shortcuts)
      ..where((row) => row.categoryId.equals(fromId) & row.deletedAt.isNull());
    for (final row in await shortcuts.get()) {
      await change.update(
        _db.shortcuts,
        row.id,
        ShortcutsCompanion(categoryId: Value(intoId)),
      );
    }
    final schedules = _db.select(_db.schedules)
      ..where((row) => row.categoryId.equals(fromId) & row.deletedAt.isNull());
    for (final row in await schedules.get()) {
      await change.update(
        _db.schedules,
        row.id,
        SchedulesCompanion(categoryId: Value(intoId)),
      );
    }
    await change.update(
      _db.categories,
      fromId,
      CategoriesCompanion(
        mergedIntoId: Value(intoId),
        archivedAt: Value(change.at),
      ),
    );
  }

  /// A merged category no longer exists for the user.
  Future<List<Category>> _current() async => [
    for (final category in await _context.read.categories.get())
      if (category.mergedIntoId == null) category,
  ];

  Iterable<Category> _childrenOf(List<Category> all, String id) =>
      all.where((category) => category.parentId == id);

  void _checkParent(List<Category> all, String parentId, CategoryType type) {
    final parent = all.find((category) => category.id == parentId);
    if (parent.parentId != null || parent.type != type) {
      throw const ActionRefused(ActionProblem.parentNotAllowed);
    }
  }

  String _freeName(
    List<Category> all,
    String name,
    CategoryType type,
    String? parentId, {
    String? except,
  }) {
    final clean = cleanName(name);
    for (final category in all) {
      if (category.id != except &&
          category.type == type &&
          category.parentId == parentId &&
          isSameName(category.name, clean)) {
        throw ActionRefused(ActionProblem.nameTaken, existingId: category.id);
      }
    }
    return clean;
  }
}

/// Adds the built-in categories that this device does not have. Returns
/// whether it added one.
Future<bool> insertBuiltIn(ActionContext context, Change change) async {
  final db = context.database;
  final have = {for (final row in await db.select(db.categories).get()) row.id};
  var isAdded = false;
  for (final id in BuiltInCategory.ids) {
    if (have.contains(id)) continue;
    await change.insert(
      db.categories,
      CategoriesCompanion.insert(
        id: id,
        createdAt: change.at,
        name: BuiltInCategory.names[id]!,
        type: CategoryType.expense,
      ),
    );
    isAdded = true;
  }
  return isAdded;
}
