import 'package:drift/drift.dart';

import '../domain/models.dart';
import '../domain/schedules.dart';
import 'converters.dart';

// References between tables are checked by the actions, not by SQLite. Sync
// brings rows in the order they last changed, so a row can arrive before the
// one it refers to. The server does enforce them.

/// The columns of every table that is copied to the server.
abstract class SyncedTable extends Table {
  TextColumn get id => text()();
  TextColumn get createdAt => text().map(const TimeText())();

  /// Set by the server. Null until the row has been synced.
  TextColumn get updatedAt => text().map(const TimeText()).nullable()();
  IntColumn get serverSeq => integer().nullable()();

  TextColumn get deletedAt => text().map(const TimeText()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ProfileRow')
class Profiles extends SyncedTable {
  TextColumn get baseCurrency => text().map(const CurrencyText())();
  TextColumn get language => text()();

  /// Local time as `hh:mm`, or null when the evening reminder is off.
  TextColumn get reminderTime => text().nullable()();
  BoolColumn get headsUpOn => boolean().withDefault(const Constant(true))();
}

@DataClassName('WalletRow')
class Wallets extends SyncedTable {
  TextColumn get name => text()();
  TextColumn get type => text().map(const EnumText(WalletType.values))();
  TextColumn get currency => text().map(const CurrencyText())();
  IntColumn get openingMinor => integer()();
  TextColumn get openingDate => text().map(const DateText())();
  TextColumn get openingRate => text().map(const RateText()).nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get archivedAt => text().map(const TimeText()).nullable()();
}

@DataClassName('CategoryRow')
class Categories extends SyncedTable {
  TextColumn get name => text()();
  TextColumn get type => text().map(const EnumText(CategoryType.values))();
  TextColumn get parentId => text().nullable()();
  TextColumn get mergedIntoId => text().nullable()();
  TextColumn get archivedAt => text().map(const TimeText()).nullable()();
}

@DataClassName('PersonRow')
class People extends SyncedTable {
  TextColumn get name => text()();
  TextColumn get aliases => text().map(const NamesText())();
  TextColumn get archivedAt => text().map(const TimeText()).nullable()();
}

@DataClassName('EntryRow')
@TableIndex(name: 'entries_by_date', columns: {#occurredOn})
@TableIndex(name: 'entries_by_group', columns: {#groupId})
class Entries extends SyncedTable {
  TextColumn get kind => text().map(const EnumText(EntryKind.values))();
  TextColumn get occurredOn => text().map(const DateText())();
  TextColumn get walletId => text().nullable()();
  TextColumn get currency => text().map(const CurrencyText())();
  IntColumn get amountMinor =>
      integer().check(const CustomExpression('amount_minor > 0'))();
  TextColumn get toWalletId => text().nullable()();
  TextColumn get toCurrency => text().map(const CurrencyText()).nullable()();
  IntColumn get toAmountMinor => integer().nullable().check(
    const CustomExpression('to_amount_minor > 0'),
  )();
  TextColumn get categoryId => text().nullable()();
  TextColumn get personId => text().nullable()();
  TextColumn get rate => text().map(const RateText()).nullable()();
  TextColumn get rateSource =>
      text().map(const EnumText(RateSource.values)).nullable()();
  IntColumn get baseMinor => integer().nullable()();
  TextColumn get baseCurrency => text().map(const CurrencyText()).nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get rawText => text().nullable()();
  TextColumn get groupId => text().nullable()();
  TextColumn get refundOfId => text().nullable()();
  TextColumn get scheduleEventId => text().nullable()();
  TextColumn get source => text().map(const EnumText(EntrySource.values))();
}

@DataClassName('ShortcutRow')
class Shortcuts extends SyncedTable {
  TextColumn get label => text()();
  TextColumn get kind => text().map(const EnumText(EntryKind.values))();
  TextColumn get currency => text().map(const CurrencyText())();
  IntColumn get amountMinor => integer().nullable()();
  TextColumn get walletId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get personId => text().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('ScheduleRow')
class Schedules extends SyncedTable {
  TextColumn get name => text()();
  TextColumn get kind => text().map(const EnumText(EntryKind.values))();
  TextColumn get currency => text().map(const CurrencyText())();
  IntColumn get amountMinor => integer()();
  TextColumn get amountMode => text().map(const EnumText(AmountMode.values))();
  TextColumn get walletId => text().nullable()();
  TextColumn get toWalletId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get personId => text().nullable()();
  TextColumn get startOn => text().map(const DateText())();
  IntColumn get everyN => integer()();
  TextColumn get unit => text().map(const EnumText(RepeatUnit.values))();
  TextColumn get endOn => text().map(const DateText()).nullable()();
  BoolColumn get autoSave => boolean().withDefault(const Constant(false))();
}

@DataClassName('ScheduleEventRow')
class ScheduleEvents extends SyncedTable {
  TextColumn get scheduleId => text()();
  TextColumn get dueOn => text().map(const DateText())();
  TextColumn get status =>
      text().map(const EnumText(ScheduleEventStatus.values))();
  TextColumn get postponedTo => text().map(const DateText()).nullable()();
  TextColumn get entryId => text().nullable()();
}

@DataClassName('WishRow')
class Wishes extends SyncedTable {
  TextColumn get name => text()();
  IntColumn get priceMinor => integer()();
  TextColumn get currency => text().map(const CurrencyText())();
  TextColumn get doneAt => text().map(const TimeText()).nullable()();
}

/// Market rates copied from the server: units of [currency] per one US dollar.
@DataClassName('ExchangeRateRow')
class ExchangeRates extends Table {
  TextColumn get rateOn => text().map(const DateText())();
  TextColumn get currency => text().map(const CurrencyText())();
  TextColumn get perUsd => text().map(const RateText())();

  @override
  Set<Column<Object>> get primaryKey => {rateOn, currency};
}

/// Saved changes that the server does not have yet, in order.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get changeId => text().unique()();
  TextColumn get createdAt => text().map(const TimeText())();

  /// A JSON list of the row changes that must be applied together.
  TextColumn get payload => text()();

  /// Why the server refused this change, if it did.
  TextColumn get error => text().nullable()();
}

/// One row: where this device's last sync ended.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  IntColumn get id => integer()
      .check(const CustomExpression('id = 1'))
      .withDefault(const Constant(1))();
  IntColumn get lastServerSeq => integer().withDefault(const Constant(0))();
  TextColumn get lastSyncAt => text().map(const TimeText()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Text that was typed but not saved as entries yet.
@DataClassName('DraftRow')
class Drafts extends Table {
  TextColumn get name => text()();
  TextColumn get content => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}
