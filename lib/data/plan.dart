import 'package:dwaneeq_core/dwaneeq_core.dart';

import 'ledger.dart';

/// What is left for this month after its bills.
FreeToSpend freeToSpend(Ledger ledger, CalendarDate today) =>
    calculateFreeToSpend(
      walletBalances: ledger.balances,
      personBalances: ledger.debts,
      schedules: ledger.schedules,
      events: ledger.events,
      entries: ledger.entries,
      baseCurrency: ledger.base,
      today: today,
    );
