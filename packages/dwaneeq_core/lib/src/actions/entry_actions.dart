import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../data/reader.dart';
import '../domain/balances.dart';
import '../domain/calendar_date.dart';
import '../domain/currency_cost.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/reports.dart';
import '../domain/schedules.dart';
import '../domain/validation.dart';
import 'category_actions.dart';
import 'context.dart';
import 'problems.dart';
import 'rate_actions.dart';

/// What the user decides about an entry. The rest is filled in when saving.
final class EntryInput {
  const EntryInput({
    this.id,
    required this.kind,
    required this.occurredOn,
    required this.amount,
    this.walletId,
    this.toWalletId,
    this.toAmount,
    this.categoryId,
    this.personId,
    this.rate,
    this.note = '',
    this.rawText,
    this.refundOfId,
  });

  /// The entry to change, or null for a new one.
  final String? id;

  final EntryKind kind;
  final CalendarDate occurredOn;
  final Money amount;
  final String? walletId;
  final String? toWalletId;
  final Money? toAmount;
  final String? categoryId;
  final String? personId;

  /// A rate typed by the user. Null uses the rate of the day, and replaces a
  /// rate that was typed before.
  final Rate? rate;
  final String note;
  final String? rawText;
  final String? refundOfId;
}

final class EntryActions {
  const EntryActions(this._context, this._rates);

  final ActionContext _context;
  final RateActions _rates;
  LocalDatabase get _db => _context.database;

  /// Saves [inputs] as one new entry, or as one group if there are several.
  Future<List<Entry>> add(List<EntryInput> inputs) async =>
      (await addAll([inputs])).single;

  /// Saves several entries or groups in their order. If one of them is wrong,
  /// nothing is saved.
  ///
  /// Only old history, [isHistory], can be without a wallet. It counts in
  /// reports and in no balance.
  Future<List<List<Entry>>> addAll(
    List<List<EntryInput>> groups, {
    bool isHistory = false,
  }) => _context.change((change) async {
    final saved = <List<Entry>>[];
    var order = 0;
    for (final inputs in groups) {
      if (inputs.any((input) => input.id != null)) {
        throw ArgumentError('A new entry has no id yet');
      }
      saved.add(
        await _save(
          change,
          inputs,
          groupId: inputs.length > 1 ? newId() : null,
          source: isHistory ? EntrySource.import : EntrySource.app,
          order: order,
        ),
      );
      order += inputs.length;
    }
    return saved;
  });

  /// Replaces the entry [id], and its whole group if it has one, with
  /// [inputs]. A row of the group that is not in [inputs] is deleted.
  Future<List<Entry>> edit(String id, List<EntryInput> inputs) =>
      _context.change((change) async {
        final group = await _groupOf(id);
        final kept = {for (final input in inputs) ?input.id};
        if (!group.map((entry) => entry.id).toSet().containsAll(kept)) {
          throw const ActionRefused(ActionProblem.notFound);
        }
        if (inputs.isEmpty) throw ArgumentError('Use delete instead');
        final saved = await _save(
          change,
          inputs,
          existing: {for (final entry in group) entry.id: entry},
          groupId: group.first.groupId ?? (inputs.length > 1 ? newId() : null),
        );
        for (final entry in group) {
          if (!kept.contains(entry.id)) await _delete(change, entry);
        }
        return saved;
      });

  /// Changes the category, person or wallet of many entries, each given as one
  /// id of its group. What a value does not fit stays as it is: for example,
  /// an expense category does not fit income.
  ///
  /// Returns the changed groups as they were, for [replaceAll] to undo.
  Future<List<List<EntryInput>>> reassign(
    Iterable<String> ids, {
    String? categoryId,
    String? personId,
    String? walletId,
  }) => _context.change((change) async {
    final category = categoryId == null
        ? null
        : (await _context.read.categories.get()).find(
            (category) => category.id == categoryId,
          );
    final wallet = walletId == null
        ? null
        : (await _context.read.wallets.get()).find(
            (wallet) => wallet.id == walletId,
          );
    final before = <List<EntryInput>>[];
    final after = <List<EntryInput>>[];
    for (final id in ids) {
      final group = await _groupOf(id);
      final canMove =
          wallet != null &&
          group.every(
            (entry) =>
                entry.walletId != null &&
                entry.kind != EntryKind.transfer &&
                entry.amount.currency == wallet.currency,
          );
      final canHavePerson =
          personId != null &&
          group.length == 1 &&
          group.single.kind != EntryKind.transfer &&
          !group.single.kind.isForgiveness &&
          !_isCorrection(group.single.kind);
      var isChanged = false;
      final inputs = [
        for (final entry in group)
          () {
            final newCategory =
                category != null && entry.kind.categoryType == category.type
                ? category.id
                : entry.categoryId;
            final newPerson = canHavePerson ? personId : entry.personId;
            final newWallet = canMove ? walletId : entry.walletId;
            isChanged |=
                newCategory != entry.categoryId ||
                newPerson != entry.personId ||
                newWallet != entry.walletId;
            return _inputOf(
              entry,
              categoryId: newCategory,
              personId: newPerson,
              walletId: newWallet,
            );
          }(),
      ];
      if (!isChanged) continue;
      after.add(inputs);
      before.add([
        for (final entry in group)
          _inputOf(
            entry,
            categoryId: entry.categoryId,
            personId: entry.personId,
            walletId: entry.walletId,
          ),
      ]);
    }
    await replaceAll(after);
    return before;
  });

  /// Saves changed groups. Either all of them are saved or none.
  Future<void> replaceAll(List<List<EntryInput>> groups) =>
      _context.change((change) async {
        for (final inputs in groups) {
          await edit(inputs.first.id!, inputs);
        }
      });

  EntryInput _inputOf(
    Entry entry, {
    required String? categoryId,
    required String? personId,
    required String? walletId,
  }) => EntryInput(
    id: entry.id,
    kind: entry.kind,
    occurredOn: entry.occurredOn,
    amount: entry.amount,
    walletId: walletId,
    toWalletId: entry.toWalletId,
    toAmount: entry.toAmount,
    categoryId: categoryId,
    personId: personId,
    // Any other rate is kept, because the day does not change.
    rate: entry.rateSource == RateSource.user ? entry.rate : null,
    note: entry.note,
    refundOfId: entry.refundOfId,
  );

  /// Deletes the entry [id] and the rest of its group.
  Future<void> delete(String id) => _context.change((change) async {
    for (final entry in await _groupOf(id)) {
      await _delete(change, entry);
    }
  });

  /// Undoes [delete].
  Future<void> restore(String id) => _context.change((change) async {
    final row = await (_db.select(
      _db.entries,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) throw const ActionRefused(ActionProblem.notFound);
    if (row.deletedAt == null) return;
    // Rows that an earlier edit removed from the group stay deleted.
    final together = row.groupId == null
        ? [row]
        : await (_db.select(_db.entries)..where(
                (other) =>
                    other.groupId.equals(row.groupId!) &
                    other.deletedAt.equalsValue(row.deletedAt),
              ))
              .get();
    for (final row in together) {
      await change.restore(_db.entries, row.id);
      final eventId = row.scheduleEventId;
      if (eventId == null) continue;
      await change.put(
        _db.scheduleEvents,
        eventId,
        ScheduleEventsCompanion(
          status: const Value(ScheduleEventStatus.confirmed),
          postponedTo: const Value(null),
          entryId: Value(row.id),
        ),
      );
    }
  });

  /// Makes the wallet's balance equal to [real], the amount the user counted.
  /// Returns null if it already is.
  Future<Entry?> correctBalance(String walletId, Money real) =>
      _context.change((change) async {
        final wallets = await _context.read.wallets.get();
        wallets.find((wallet) => wallet.id == walletId);
        final entries = await _context.read.entries().get();
        final correction = balanceCorrection(
          calculated: walletBalances(wallets, entries)[walletId]!,
          real: real,
        );
        if (correction == null) return null;
        final saved = await add([
          EntryInput(
            kind: correction.kind,
            occurredOn: _context.today,
            amount: correction.amount,
            walletId: walletId,
          ),
        ]);
        return saved.single;
      });

  /// Saves the entry of a confirmed schedule date. Its id comes from the date,
  /// so two devices that confirm it make the same entry.
  Future<Entry> addForEvent(String eventId, EntryInput input) =>
      _context.change((change) async {
        final saved = await _save(change, [input], scheduleEventId: eventId);
        return saved.single;
      });

  Future<List<Entry>> _groupOf(String id) async {
    final live = _db.select(_db.entries)
      ..where((row) => row.deletedAt.isNull());
    final entry = await (live..where((row) => row.id.equals(id)))
        .getSingleOrNull();
    if (entry == null) throw const ActionRefused(ActionProblem.notFound);
    if (entry.groupId == null) return [entryOf(entry)];
    final group = _db.select(_db.entries)
      ..where(
        (row) => row.deletedAt.isNull() & row.groupId.equals(entry.groupId!),
      );
    return (await group.get()).map(entryOf).toList();
  }

  Future<void> _delete(Change change, Entry entry) async {
    await change.delete(_db.entries, entry.id);
    final eventId = entry.scheduleEventId;
    if (eventId == null) return;
    final event = (await _context.read.scheduleEvents.get())
        .where((event) => event.id == eventId)
        .firstOrNull;
    if (event == null) return;
    final schedule = (await _context.read.schedules.get())
        .where((schedule) => schedule.id == event.scheduleId)
        .firstOrNull;
    if (schedule != null && schedule.autoSave) {
      // If the date waited again, the app would save the same entry again.
      await change.update(
        _db.scheduleEvents,
        eventId,
        const ScheduleEventsCompanion(
          status: Value(ScheduleEventStatus.skipped),
          entryId: Value(null),
        ),
      );
    } else {
      await change.delete(_db.scheduleEvents, eventId);
    }
  }

  Future<List<Entry>> _save(
    Change change,
    List<EntryInput> inputs, {
    Map<String, Entry> existing = const {},
    String? groupId,
    String? scheduleEventId,
    EntrySource source = EntrySource.app,
    int order = 0,
  }) async {
    final base = await _context.baseCurrency();
    final wallets = {
      for (final wallet in await _context.read.wallets.get()) wallet.id: wallet,
    };
    if (inputs.any((input) => BuiltInCategory.contains(input.categoryId))) {
      await insertBuiltIn(_context, change);
    }
    final allCategories = await _context.read.categories.get();
    final categories = {for (final c in allCategories) c.id: c};
    final tree = CategoryTree(allCategories);
    final people = {
      for (final person in await _context.read.people.get()) person.id,
    };

    final debts = inputs.any((input) => input.kind.isForgiveness)
        ? personBalances(
            (await _context.read.entries().get()).where(
              (entry) => !existing.containsKey(entry.id),
            ),
          )
        : const <String, Map<Currency, Money>>{};

    final entries = <Entry>[];
    final problems = <List<EntryProblem>>[];
    for (final (index, input) in inputs.indexed) {
      final old = existing[input.id];
      final purchase = await _purchase(input.refundOfId);
      final value = await _valueOf(input, old, purchase, base);
      final entry = Entry(
        id:
            old?.id ??
            (scheduleEventId == null
                ? newId()
                : derivedId(scheduleEventId, 'entry')),
        kind: input.kind,
        occurredOn: input.occurredOn,
        // Keeps the order of what is saved together.
        createdAt:
            old?.createdAt ??
            change.at.add(Duration(microseconds: order + index)),
        amount: input.amount,
        walletId: input.walletId,
        toWalletId: input.toWalletId,
        toAmount: input.toAmount,
        categoryId: tree.resolve(input.categoryId)?.id ?? input.categoryId,
        personId: input.personId,
        rate: value.rate,
        rateSource: value.source,
        base: value.base,
        note: input.note.trim(),
        rawText: input.rawText ?? old?.rawText,
        groupId: groupId,
        refundOfId: input.refundOfId,
        scheduleEventId: old?.scheduleEventId ?? scheduleEventId,
        source: old?.source ?? source,
      );
      entries.add(entry);
      problems.add([
        ...validateEntry(
          entry,
          wallets: wallets,
          categories: categories,
          baseCurrency: base,
          today: _context.today,
        ),
        if (entry.personId != null && !people.contains(entry.personId))
          EntryProblem.personUnknown,
        if (entry.refundOfId != null &&
            (purchase == null ||
                purchase.kind != EntryKind.expense ||
                entry.kind != EntryKind.refund))
          EntryProblem.refundOfUnknown,
        if (entry.kind.isForgiveness &&
            entry.amount >
                owedUnder(
                  entry.kind,
                  debts[entry.personId]?[entry.amount.currency] ??
                      Money.zero(entry.amount.currency),
                ))
          EntryProblem.forgivesTooMuch,
      ]);
    }
    if (problems.any((list) => list.isNotEmpty)) {
      throw EntriesRefused(problems);
    }
    for (final entry in entries) {
      await change.put(_db.entries, entry.id, rowOfEntry(entry));
    }
    return entries;
  }

  /// A purchase keeps its rate even after it is deleted.
  Future<Entry?> _purchase(String? id) async {
    if (id == null) return null;
    final row = await (_db.select(
      _db.entries,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : entryOf(row);
  }

  /// The fixed base value and the rate it comes from (spec section 4).
  Future<_Value> _valueOf(
    EntryInput input,
    Entry? old,
    Entry? purchase,
    Currency base,
  ) async {
    final amount = input.amount;
    final kind = input.kind;
    if (amount.currency == base) {
      return (base: amount, rate: null, source: null);
    }
    // Debts are counted in their own currency only.
    if (kind == EntryKind.given || kind == EntryKind.received) return _noValue;
    if (!amount.isPositive) return _noValue;

    // A conversion's value is the base amount that arrived. The rate is kept
    // only to compare with the market.
    final isToBase =
        kind == EntryKind.transfer && input.toAmount?.currency == base;
    final isInsideOneCurrency =
        kind == EntryKind.transfer &&
        input.toAmount?.currency == amount.currency;
    if (isInsideOneCurrency) return _noValue;
    _Value at(Rate rate, RateSource? source) => (
      base: isToBase ? null : rate.convert(amount, base),
      rate: rate,
      source: source,
    );

    final typed = input.rate;
    final sameRate =
        old != null &&
        old.amount.currency == amount.currency &&
        (typed == null ? _isSameMoment(old, input) : typed == old.rate);
    if (sameRate) {
      // Imported history has a real base value that no rate gives exactly.
      if (old.amount == amount &&
          old.base != null &&
          !isToBase &&
          _isCorrection(old.kind) == _isCorrection(kind)) {
        return (base: old.base, rate: old.rate, source: old.rateSource);
      }
      if (old.rate != null) return at(old.rate!, old.rateSource);
    }
    if (typed != null) return at(typed, RateSource.user);

    if (kind == EntryKind.refund &&
        purchase?.rate != null &&
        purchase!.amount.currency == amount.currency) {
      return at(purchase.rate!, purchase.rateSource);
    }
    if (_isCorrection(kind)) {
      final value = await _averageCost(input, base);
      if (value != null) return (base: value, rate: null, source: null);
    }
    final found = await _rates.suggest(amount.currency, input.occurredOn);
    return found == null ? _noValue : at(found.rate, found.source);
  }

  /// The old rate was not typed, and what decides it is unchanged.
  bool _isSameMoment(Entry old, EntryInput input) =>
      old.rateSource != RateSource.user &&
      old.occurredOn == input.occurredOn &&
      old.refundOfId == input.refundOfId;

  /// What [input]'s amount cost on average, or null if nothing was held.
  Future<Money?> _averageCost(EntryInput input, Currency base) async {
    final entries = await _context.read.entries(to: input.occurredOn).get();
    final wallets = await _context.read.wallets.get();
    final position = calculateCurrencyCosts(
      wallets: wallets.where((w) => w.openingDate <= input.occurredOn),
      entries: entries.where((entry) => entry.id != input.id),
      baseCurrency: base,
    ).positions[input.amount.currency];
    if (position == null || !position.held.isPositive) return null;
    return Money(
      proportion(position.cost.minor, input.amount.minor, position.held.minor),
      base,
    );
  }
}

typedef _Value = ({Money? base, Rate? rate, RateSource? source});

bool _isCorrection(EntryKind kind) =>
    kind == EntryKind.adjustUp || kind == EntryKind.adjustDown;

const _Value _noValue = (base: null, rate: null, source: null);
