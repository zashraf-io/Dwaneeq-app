import 'package:dwaneeq_core/dwaneeq_core.dart';

import 'ledger.dart';

/// All entries as a table for a spreadsheet, oldest first. [headers] has one
/// text for each column.
String entriesCsv(
  Ledger ledger, {
  required List<String> headers,
  required String Function(EntryKind kind) kindName,
}) {
  final rows = [
    headers,
    for (final entry in ledger.entries)
      [
        '${entry.occurredOn}',
        kindName(entry.kind),
        entry.amount.toDecimalString(),
        entry.amount.currency.code,
        entry.base?.toDecimalString() ?? '',
        ledger.tree.topLevel(entry.categoryId)?.name ?? '',
        switch (ledger.tree.resolve(entry.categoryId)) {
          Category(parentId: String(), :final name) => name,
          _ => '',
        },
        ledger.peopleById[entry.personId]?.name ?? '',
        ledger.walletsById[entry.walletId]?.name ?? '',
        ledger.walletsById[entry.toWalletId]?.name ?? '',
        entry.toAmount?.toDecimalString() ?? '',
        entry.toAmount?.currency.code ?? '',
        entry.note,
      ],
  ];
  // Excel reads Arabic correctly only after this mark.
  return '﻿${rows.map((row) => row.map(csvCell).join(',')).join('\r\n')}'
      '\r\n';
}

String csvCell(String text) {
  // A spreadsheet would run text that looks like a formula.
  final safe =
      text.startsWith(RegExp(r'[=+\-@\t\r]')) && num.tryParse(text) == null
      ? "'$text"
      : text;
  return safe.contains(RegExp('[",\r\n]'))
      ? '"${safe.replaceAll('"', '""')}"'
      : safe;
}
