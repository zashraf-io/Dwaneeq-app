import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import 'context.dart';
import 'problems.dart';
import 'wallet_actions.dart';

final class ProfileActions {
  const ProfileActions(this._context, this._wallets);

  final ActionContext _context;
  final WalletActions _wallets;
  LocalDatabase get _db => _context.database;

  /// The first setup. The first of [wallets] becomes the default.
  Future<void> setUp({
    required Currency baseCurrency,
    required String language,
    required List<WalletInput> wallets,
  }) => _context.change((change) async {
    if (wallets.isEmpty) throw ArgumentError('At least one wallet is needed');
    if (await _context.read.profile.get() != null) {
      throw const ActionRefused(ActionProblem.alreadySetUp);
    }
    await change.insert(
      _db.profiles,
      ProfilesCompanion.insert(
        id: newId(),
        createdAt: change.at,
        baseCurrency: baseCurrency,
        language: language,
      ),
    );
    for (final wallet in wallets) {
      await _wallets.add(wallet);
    }
  });

  Future<void> edit({
    required String language,
    required String? reminderTime,
    required bool headsUpOn,
  }) => _context.change((change) async {
    final profile = await _profile();
    await change.update(
      _db.profiles,
      profile.id,
      ProfilesCompanion(
        language: Value(language),
        reminderTime: Value(reminderTime),
        headsUpOn: Value(headsUpOn),
      ),
    );
  });

  /// Possible only while nothing has a value in the old base currency.
  Future<void> changeBaseCurrency(Currency currency) =>
      _context.change((change) async {
        final profile = await _profile();
        if (currency == profile.baseCurrency) return;
        // Deleted entries count too, because they can be restored.
        final anyEntry = await (_db.select(_db.entries)..limit(1)).get();
        if (anyEntry.isNotEmpty) {
          throw const ActionRefused(ActionProblem.baseCurrencyFixed);
        }
        for (final wallet in await _context.read.wallets.get()) {
          if (wallet.currency != currency && !wallet.opening.isZero) {
            throw const ActionRefused(ActionProblem.openingRateMissing);
          }
          await change.update(
            _db.wallets,
            wallet.id,
            const WalletsCompanion(openingRate: Value(null)),
          );
        }
        await change.update(
          _db.profiles,
          profile.id,
          ProfilesCompanion(baseCurrency: Value(currency)),
        );
      });

  Future<Profile> _profile() async =>
      await _context.read.profile.get() ??
      (throw const ActionRefused(ActionProblem.notSetUp));
}
