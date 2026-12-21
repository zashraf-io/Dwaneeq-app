import '../domain/validation.dart';

/// Why an action other than saving an entry cannot be done.
enum ActionProblem {
  alreadySetUp,
  notSetUp,
  notFound,
  nameEmpty,
  nameTaken,

  /// Something that was used can only be archived or merged.
  inUse,
  dateInFuture,
  openingRateMissing,

  /// The base currency is fixed once there are entries.
  baseCurrencyFixed,

  /// A wallet's currency is fixed once the wallet is used.
  walletCurrencyFixed,
  isDefaultWallet,
  isArchived,

  /// Only two levels are allowed, and both have the same type.
  parentNotAllowed,
  mergeNotAllowed,

  /// A category that the app made cannot be changed.
  builtInCategory,

  /// The schedule's values do not fit together.
  scheduleWrong,

  /// New repeat dates must start after the dates already dealt with.
  scheduleStartTooEarly,

  /// The date is not one of the schedule's waiting dates.
  notWaiting,
  postponedDateWrong,
}

final class ActionRefused implements Exception {
  const ActionRefused(this.problem, {this.existingId});

  final ActionProblem problem;

  /// For [ActionProblem.nameTaken], what already has the name.
  final String? existingId;

  @override
  String toString() => 'ActionRefused: ${problem.name}';
}

/// Nothing was saved. [problems] has one list for each entry that was given.
final class EntriesRefused implements Exception {
  const EntriesRefused(this.problems);

  final List<List<EntryProblem>> problems;

  @override
  String toString() =>
      'EntriesRefused: ${problems.map((p) => p.map((e) => e.name)).toList()}';
}
