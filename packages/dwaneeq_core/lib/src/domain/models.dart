import 'calendar_date.dart';
import 'money.dart';

enum WalletType { cash, card, bank, online }

/// A place that holds money in exactly one currency.
final class Wallet {
  Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.opening,
    required this.openingDate,
    this.openingRate,
    this.isDefault = false,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final WalletType type;

  /// What the wallet held before the entries logged in the app.
  final Money opening;
  final CalendarDate openingDate;

  /// Needed when a foreign wallet opens with money in it.
  final Rate? openingRate;

  final bool isDefault;
  final bool isArchived;

  Currency get currency => opening.currency;
}

enum CategoryType { expense, income }

/// Categories that the app makes for itself. Each has the same id on every
/// device, so that devices that make it separately end up with one row. The
/// user cannot rename, merge or delete them, and does not pick them when
/// adding an entry.
abstract final class BuiltInCategory {
  /// What a transfer costs, paid apart from the transferred amount.
  static const transferFees = '5a1b0d3e-7c24-4f6a-9b58-0d2f7e41c001';

  static const ids = {transferFees};

  /// The name before the app knows the user's language.
  static const names = {transferFees: 'Transfer fees'};

  static bool contains(String? id) => ids.contains(id);
}

final class Category {
  Category({
    required this.id,
    required this.name,
    required this.type,
    this.parentId,
    this.mergedIntoId,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final CategoryType type;
  final String? parentId;

  /// Where this category's entries went when it was merged.
  final String? mergedIntoId;
  final bool isArchived;

  bool get isBuiltIn => BuiltInCategory.contains(id);

  Category withName(String name) => Category(
    id: id,
    name: name,
    type: type,
    parentId: parentId,
    mergedIntoId: mergedIntoId,
    isArchived: isArchived,
  );
}

final class Person {
  Person({
    required this.id,
    required this.name,
    this.aliases = const [],
    this.isArchived = false,
  });

  final String id;
  final String name;

  /// Other spellings of the name.
  final List<String> aliases;
  final bool isArchived;
}

/// The user's own settings.
final class Profile {
  Profile({
    required this.id,
    required this.baseCurrency,
    required this.language,
    this.reminderTime,
    this.headsUpOn = true,
  });

  final String id;
  final Currency baseCurrency;
  final String language;

  /// Local time as `hh:mm`, or null when the evening reminder is off.
  final String? reminderTime;
  final bool headsUpOn;
}

enum EntryKind {
  expense,
  income,

  /// Money back for something the user bought. Reduces spending.
  refund,
  transfer,

  /// Lent, paid for someone, or repaid by the user.
  given,

  /// Borrowed, kept for someone, or repaid to the user.
  received,
  forgivenByMe,
  forgivenToMe,
  adjustDown,
  adjustUp;

  /// The category type this kind uses, or null if it takes no category.
  CategoryType? get categoryType => switch (this) {
    expense || refund => CategoryType.expense,
    income => CategoryType.income,
    _ => null,
  };

  bool get needsPerson => switch (this) {
    given || received || forgivenByMe || forgivenToMe => true,
    _ => false,
  };

  bool get isForgiveness => this == forgivenByMe || this == forgivenToMe;

  /// Effect on [Entry.walletId]: 1 adds money, -1 removes it.
  int get walletSign => switch (this) {
    income || refund || received || adjustUp => 1,
    expense || transfer || given || adjustDown => -1,
    forgivenByMe || forgivenToMe => 0,
  };

  /// Effect on the person's balance. A positive balance means they owe the
  /// user.
  int get personSign => switch (this) {
    given || forgivenToMe => 1,
    received || forgivenByMe => -1,
    _ => 0,
  };

  int get spendingSign => switch (this) {
    expense || forgivenByMe || adjustDown => 1,
    refund => -1,
    _ => 0,
  };

  int get incomeSign => switch (this) {
    income || forgivenToMe => 1,
    _ => 0,
  };
}

enum RateSource { user, market, estimate }

enum EntrySource { app, import, agent }

/// One row of the user's history. The amount is always positive; [kind]
/// decides what it does.
final class Entry {
  Entry({
    required this.id,
    required this.kind,
    required this.occurredOn,
    required this.createdAt,
    required this.amount,
    this.walletId,
    this.toWalletId,
    this.toAmount,
    this.categoryId,
    this.personId,
    this.rate,
    this.rateSource,
    this.base,
    this.note = '',
    this.rawText,
    this.groupId,
    this.refundOfId,
    this.scheduleEventId,
    this.source = EntrySource.app,
  });

  final String id;
  final EntryKind kind;
  final CalendarDate occurredOn;
  final DateTime createdAt;
  final String? walletId;
  final Money amount;

  /// Transfers only.
  final String? toWalletId;
  final Money? toAmount;

  final String? categoryId;
  final String? personId;

  /// Base currency per one unit of [amount]'s currency.
  final Rate? rate;
  final RateSource? rateSource;

  /// The fixed value in base currency. It never follows later rates.
  final Money? base;

  final String note;
  final String? rawText;
  final String? groupId;
  final String? refundOfId;
  final String? scheduleEventId;
  final EntrySource source;

  /// Imported history that counts in reports but not in any balance.
  bool get isReportOnly => walletId == null && !kind.isForgiveness;

  /// Oldest first. Entries on one day keep the order they were created in.
  static int byTime(Entry a, Entry b) {
    final byDate = a.occurredOn.compareTo(b.occurredOn);
    if (byDate != 0) return byDate;
    final byCreation = a.createdAt.compareTo(b.createdAt);
    return byCreation != 0 ? byCreation : a.id.compareTo(b.id);
  }
}
