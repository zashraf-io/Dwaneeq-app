import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/money.dart';
import 'database.dart';

enum BackupFault {
  /// Not a Dwaneeq backup, or cut short.
  notABackup,

  /// Written by a newer version of the app.
  tooNew,
}

final class BackupUnreadable implements Exception {
  const BackupUnreadable(this.fault);

  final BackupFault fault;

  @override
  String toString() => 'BackupUnreadable: ${fault.name}';
}

/// All of one user's synced rows, including deleted ones.
final class BackupFile {
  const BackupFile({
    required this.accountId,
    required this.baseCurrency,
    required this.tables,
  });

  static const _format = 'dwaneeq-backup';

  /// Raise this when a table changes, and read the older versions here.
  static const _version = 1;

  /// Columns that only the server sets.
  static const serverColumns = {'updated_at', 'server_seq'};

  /// Throws [BackupUnreadable]. The rows themselves are checked on import.
  factory BackupFile.decode(String text) {
    try {
      // Some editors add a byte order mark when they save.
      final file =
          jsonDecode(text.replaceFirst('﻿', '')) as Map<String, dynamic>;
      if (file['format'] != _format) throw const FormatException();
      if (file['version'] as int > _version) {
        throw const BackupUnreadable(BackupFault.tooNew);
      }
      return BackupFile(
        accountId: file['account_id'] as String,
        baseCurrency: Currency.of(file['base_currency'] as String),
        tables: {
          for (final MapEntry(:key, :value)
              in (file['tables'] as Map<String, dynamic>).entries)
            key: (value as List<dynamic>).cast<Map<String, dynamic>>().toList(),
        },
      );
    } on BackupUnreadable {
      rethrow;
    } catch (_) {
      throw const BackupUnreadable(BackupFault.notABackup);
    }
  }

  /// Reads everything in [database] at one moment.
  static Future<BackupFile> read(
    LocalDatabase database, {
    required String accountId,
    required Currency baseCurrency,
  }) => database.transaction(() async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in database.syncedTables) {
      final name = table.actualTableName;
      final rows = await database
          .customSelect('SELECT * FROM $name ORDER BY created_at, id')
          .get();
      tables[name] = [
        for (final row in rows)
          {
            for (final column in table.$columns)
              if (!serverColumns.contains(column.name))
                column.name: column.type == DriftSqlType.bool
                    ? row.read<bool>(column.name)
                    : row.data[column.name],
          },
      ];
    }
    return BackupFile(
      accountId: accountId,
      baseCurrency: baseCurrency,
      tables: tables,
    );
  });

  final String accountId;
  final Currency baseCurrency;

  /// Rows by table name. Money is in the smallest unit.
  final Map<String, List<Map<String, Object?>>> tables;

  String encode() => const JsonEncoder.withIndent(' ').convert({
    'format': _format,
    'version': _version,
    'account_id': accountId,
    'base_currency': baseCurrency.code,
    'tables': tables,
  });
}
