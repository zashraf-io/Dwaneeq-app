import 'package:dwaneeq_core/dwaneeq_core.dart';

import 'ledger.dart';

/// What is left for this month. Scheduled bills are not in the app yet.
FreeToSpend freeToSpend(Ledger ledger, CalendarDate today) =>
    calculateFreeToSpend(
      walletBalances: ledger.balances,
      personBalances: ledger.debts,
      schedules: const [],
      events: const [],
      entries: ledger.entries,
      baseCurrency: ledger.base,
      today: today,
    );
