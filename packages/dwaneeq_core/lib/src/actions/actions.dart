import '../data/database.dart';
import '../data/reader.dart';
import 'backup_actions.dart';
import 'category_actions.dart';
import 'context.dart';
import 'draft_actions.dart';
import 'entry_actions.dart';
import 'person_actions.dart';
import 'profile_actions.dart';
import 'rate_actions.dart';
import 'schedule_actions.dart';
import 'shortcut_actions.dart';
import 'wallet_actions.dart';

/// The only way to change the user's data. Each action checks the rules, then
/// saves everything or nothing.
final class Actions {
  Actions(LocalDatabase database, {DateTime Function() now = DateTime.now})
    : _context = ActionContext(database, now: now);

  final ActionContext _context;

  Reader get read => _context.read;

  late final wallets = WalletActions(_context);
  late final profile = ProfileActions(_context, wallets);
  late final categories = CategoryActions(_context);
  late final people = PersonActions(_context);
  late final rates = RateActions(_context);
  late final entries = EntryActions(_context, rates);
  late final schedules = ScheduleActions(_context, entries);
  late final backup = BackupActions(_context);
  late final drafts = DraftActions(_context);
  late final shortcuts = ShortcutActions(_context, entries, drafts);
  late final wishes = WishActions(_context);

  /// Saves several actions as one. For example, a category that is created
  /// while logging is not kept if the entry is refused.
  Future<T> together<T>(Future<T> Function() work) =>
      _context.change((_) => work());
}
