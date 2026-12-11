import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import 'context.dart';
import 'problems.dart';

final class WalletInput {
  const WalletInput({
    required this.name,
    required this.type,
    required this.opening,
    required this.openingDate,
    this.openingRate,
  });

  final String name;
  final WalletType type;
  final Money opening;
  final CalendarDate openingDate;

  /// Needed when a foreign wallet opens with money in it.
  final Rate? openingRate;
}

final class WalletActions {
  const WalletActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  /// The first wallet becomes the default.
  Future<String> add(WalletInput input) => _context.change((change) async {
    final wallets = await _context.read.wallets.get();
    final id = newId();
    final row = await _checked(input, wallets);
    await change.insert(
      _db.wallets,
      row.copyWith(
        id: Value(id),
        createdAt: Value(change.at),
        isDefault: Value(wallets.isEmpty),
        sortOrder: Value(wallets.length),
      ),
    );
    return id;
  });

  Future<void> edit(String id, WalletInput input) =>
      _context.change((change) async {
        final wallets = await _context.read.wallets.get();
        final old = wallets.find((wallet) => wallet.id == id);
        final row = await _checked(input, wallets, except: id);
        if (old.currency != input.opening.currency && await _isUsed(id)) {
          throw const ActionRefused(ActionProblem.walletCurrencyFixed);
        }
        await change.update(_db.wallets, id, row);
      });

  Future<void> makeDefault(String id) => _context.change((change) async {
    final wallets = await _context.read.wallets.get();
    if (wallets.find((wallet) => wallet.id == id).isArchived) {
      throw const ActionRefused(ActionProblem.isArchived);
    }
    for (final wallet in wallets) {
      await change.update(
        _db.wallets,
        wallet.id,
        WalletsCompanion(isDefault: Value(wallet.id == id)),
      );
    }
  });

  /// Puts the wallets in the order of [ids].
  Future<void> reorder(List<String> ids) => _context.change((change) async {
    for (final (index, id) in ids.indexed) {
      await change.update(
        _db.wallets,
        id,
        WalletsCompanion(sortOrder: Value(index)),
      );
    }
  });

  Future<void> archive(String id) => _context.change((change) async {
    await _refuseDefault(id);
    await change.update(
      _db.wallets,
      id,
      WalletsCompanion(archivedAt: Value(change.at)),
    );
  });

  Future<void> unarchive(String id) => _context.change(
    (change) => change.update(
      _db.wallets,
      id,
      const WalletsCompanion(archivedAt: Value(null)),
    ),
  );

  /// Only for a wallet that was never used.
  Future<void> delete(String id) => _context.change((change) async {
    await _refuseDefault(id);
    if (await _isUsed(id)) throw const ActionRefused(ActionProblem.inUse);
    await change.delete(_db.wallets, id);
  });

  Future<void> _refuseDefault(String id) async {
    final wallets = await _context.read.wallets.get();
    if (wallets.find((wallet) => wallet.id == id).isDefault) {
      throw const ActionRefused(ActionProblem.isDefaultWallet);
    }
  }

  Future<WalletsCompanion> _checked(
    WalletInput input,
    List<Wallet> wallets, {
    String? except,
  }) async {
    final name = cleanName(input.name);
    for (final wallet in wallets) {
      if (wallet.id != except && isSameName(wallet.name, name)) {
        throw ActionRefused(ActionProblem.nameTaken, existingId: wallet.id);
      }
    }
    if (input.openingDate > _context.today) {
      throw const ActionRefused(ActionProblem.dateInFuture);
    }
    final currency = input.opening.currency;
    final isForeign = currency != await _context.baseCurrency();
    if (isForeign && !input.opening.isZero && input.openingRate == null) {
      throw const ActionRefused(ActionProblem.openingRateMissing);
    }
    return WalletsCompanion(
      name: Value(name),
      type: Value(input.type),
      currency: Value(currency),
      openingMinor: Value(input.opening.minor),
      openingDate: Value(input.openingDate),
      openingRate: Value(isForeign ? input.openingRate : null),
    );
  }

  Future<bool> _isUsed(String id) => _context.isReferenced(id, {
    _db.entries: ['wallet_id', 'to_wallet_id'],
    _db.shortcuts: ['wallet_id'],
    _db.schedules: ['wallet_id', 'to_wallet_id'],
  });
}
