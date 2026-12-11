import 'package:drift/native.dart';
import 'package:dwaneeq/data/account.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';

final class MemoryVault implements Vault {
  final values = <String, String>{};

  @override
  Future<String?> read(String name) async => values[name];

  @override
  Future<void> write(String name, String value) async => values[name] = value;

  @override
  Future<void> delete(String name) async => values.remove(name);
}

typedef _Row = ({String table, Map<String, dynamic> row});

/// Enough of the server for the screens. The sync tests of the core use the
/// real one.
final class FakeServer {
  bool isOffline = false;
  String? refusal;
  final members = <String, bool>{};
  final _rows = <String, Map<String, _Row>>{};
  var _seq = 0;

  SyncServer lineOf(String userId) => _Line(this, userId);

  List<String> notesOf(String userId) => [
    for (final item in _rows[userId]?.values ?? const <_Row>[])
      if (item.table == 'entries' && item.row['deleted_at'] == null)
        item.row['note'] as String,
  ];

  /// Adds what another device would have sent.
  Future<void> fill(String userId, String note) async {
    final database = LocalDatabase(NativeDatabase.memory());
    await fillWith(Actions(database), note);
    await SyncEngine(database, lineOf(userId)).run();
    await database.close();
  }
}

Future<void> fillWith(Actions actions, String note) async {
  await actions.profile.setUp(
    baseCurrency: Currency.egp,
    language: 'en',
    wallets: [
      WalletInput(
        name: 'Cash',
        type: WalletType.cash,
        opening: Money.parse('1000', Currency.egp),
        openingDate: CalendarDate.parse('2026-01-01'),
      ),
    ],
  );
  await actions.entries.add([
    EntryInput(
      kind: EntryKind.expense,
      occurredOn: CalendarDate.parse('2026-01-10'),
      amount: Money.parse('10', Currency.egp),
      walletId: (await actions.read.wallets.get()).single.id,
      note: note,
    ),
  ]);
}

final class _Line implements SyncServer {
  _Line(this._server, this._userId);

  final FakeServer _server;
  final String _userId;

  @override
  Future<Object?> call(String function, Map<String, Object?> arguments) async {
    if (_server.isOffline) {
      throw const ServerException(ServerProblem.unreachable);
    }
    final rows = _server._rows[_userId] ??= {};
    switch (function) {
      case 'my_account':
        return <String, dynamic>{
          'user_id': _userId,
          'email': '$_userId@example.com',
          'is_owner': _userId == 'owner',
          'base_currency': rows.values
              .where((item) => item.table == 'profiles')
              .firstOrNull
              ?.row['base_currency'],
        };
      case 'push_changes':
        final refused = <String, dynamic>{};
        final saved = <String, _Row>{};
        for (final change in arguments['changes']! as List<dynamic>) {
          if (_server.refusal case final reason?) {
            refused[change['change_id'] as String] = reason;
            continue;
          }
          for (final item in change['rows'] as List<dynamic>) {
            final id = item['id'] as String;
            final row = {
              ...?rows[id]?.row,
              ...item['values'] as Map<String, dynamic>,
              'id': id,
              'server_seq': ++_server._seq,
              'updated_at': '2026-03-15T20:00:00.000000Z',
            };
            saved[id] = rows[id] = (table: item['table'] as String, row: row);
          }
        }
        return <String, dynamic>{
          'refused': refused,
          'rows': _sent(saved.values),
        };
      case 'pull_changes':
        final after = arguments['after']! as int;
        final found =
            rows.values
                .where((item) => item.row['server_seq'] as int > after)
                .toList()
              ..sort(
                (a, b) => (a.row['server_seq'] as int).compareTo(
                  b.row['server_seq'] as int,
                ),
              );
        return <String, dynamic>{
          'rows': _sent(found),
          'last': found.isEmpty ? after : found.last.row['server_seq'],
          'more': false,
        };
      case 'list_members':
        return [
          for (final MapEntry(:key, :value) in _server.members.entries)
            <String, dynamic>{
              'email': key,
              'active': value,
              'is_owner': key == 'owner@example.com',
              'has_joined': false,
            },
        ];
      case 'set_member':
        _server.members[arguments['member_email']! as String] =
            arguments['is_active']! as bool;
        return null;
      case 'delete_my_account':
        _server._rows.remove(_userId);
        return null;
    }
    throw const ServerException(ServerProblem.broken);
  }

  List<dynamic> _sent(Iterable<_Row> rows) => [
    for (final item in rows)
      <String, dynamic>{'table': item.table, 'row': item.row},
  ];
}
