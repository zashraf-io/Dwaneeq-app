import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/repeats.dart';
import 'context.dart';
import 'draft_actions.dart';
import 'entry_actions.dart';

final class ShortcutActions {
  const ShortcutActions(this._context, this._entries, this._drafts);

  final ActionContext _context;
  final EntryActions _entries;
  final DraftActions _drafts;
  LocalDatabase get _db => _context.database;

  /// Makes a shortcut that repeats [entry].
  Future<String> addFrom(Entry entry) => _context.change((change) async {
    if (entry.kind != EntryKind.expense && entry.kind != EntryKind.income) {
      throw ArgumentError('Only expenses and income can be repeated');
    }
    final id = newId();
    await change.insert(
      _db.shortcuts,
      ShortcutsCompanion.insert(
        id: id,
        createdAt: change.at,
        label: cleanName(entry.note),
        kind: entry.kind,
        currency: entry.amount.currency,
        amountMinor: Value(entry.amount.minor),
        walletId: Value(entry.walletId),
        categoryId: Value(entry.categoryId),
        personId: Value(entry.personId),
      ),
    );
    return id;
  });

  Future<void> setAmount(String id, Money amount) =>
      _context.change((change) async {
        final shortcut = await _find(id);
        if (!amount.isPositive || amount.currency != shortcut.amount.currency) {
          throw ArgumentError.value(amount, 'amount');
        }
        await change.update(
          _db.shortcuts,
          id,
          ShortcutsCompanion(amountMinor: Value(amount.minor)),
        );
      });

  Future<void> pin(String id, {required bool isPinned}) => _context.change(
    (change) => change.update(
      _db.shortcuts,
      id,
      ShortcutsCompanion(isPinned: Value(isPinned)),
    ),
  );

  Future<void> delete(String id) =>
      _context.change((change) => change.delete(_db.shortcuts, id));

  /// Saves the shortcut's entry today. [amount] is for this time only.
  Future<Entry> use(String id, {Money? amount}) => _context.change((
    change,
  ) async {
    final shortcut = await _find(id);
    final wallets = await _context.read.wallets.get();
    final saved = await _entries.add([
      EntryInput(
        kind: shortcut.kind,
        occurredOn: _context.today,
        amount: amount ?? shortcut.amount,
        walletId:
            shortcut.walletId ?? wallets.find((wallet) => wallet.isDefault).id,
        categoryId: shortcut.categoryId,
        personId: shortcut.personId,
        note: shortcut.label,
      ),
    ]);
    return saved.single;
  });

  static const _declinedName = 'suggestions-declined';

  /// The [repeatKey]s that this device should not offer again.
  Future<Set<String>> declined() async {
    final text = await _drafts.read(_declinedName);
    return text.isEmpty
        ? const {}
        : (jsonDecode(text) as List<dynamic>).cast<String>().toSet();
  }

  Future<void> decline(Entry entry) async => _drafts.write(
    _declinedName,
    jsonEncode([...await declined(), repeatKey(entry)]),
  );

  Future<Shortcut> _find(String id) async =>
      (await _context.read.shortcuts.get()).find((each) => each.id == id);
}

final class WishActions {
  const WishActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  Future<String> add(String name, Money price) =>
      _context.change((change) async {
        if (!price.isPositive) throw ArgumentError.value(price, 'price');
        final id = newId();
        await change.insert(
          _db.wishes,
          WishesCompanion.insert(
            id: id,
            createdAt: change.at,
            name: cleanName(name),
            priceMinor: price.minor,
            currency: price.currency,
          ),
        );
        return id;
      });

  Future<void> setDone(String id, {required bool isDone}) => _context.change(
    (change) => change.update(
      _db.wishes,
      id,
      WishesCompanion(doneAt: Value(isDone ? change.at : null)),
    ),
  );

  Future<void> delete(String id) =>
      _context.change((change) => change.delete(_db.wishes, id));

  Future<void> restore(String id) =>
      _context.change((change) => change.restore(_db.wishes, id));
}
