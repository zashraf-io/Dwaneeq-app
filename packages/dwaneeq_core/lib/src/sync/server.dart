import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Why the server cannot be used now.
enum ServerProblem {
  /// No connection, or no usable answer. It may work later.
  unreachable,

  /// The user must sign in again.
  signedOut,
  notInvited,

  /// The app must be updated before it can sync.
  appTooOld,

  /// The server has not been set up, or it has an error.
  broken,
}

final class ServerException implements Exception {
  const ServerException(this.problem, [this.details = '']);

  final ServerProblem problem;
  final String details;

  @override
  String toString() => 'ServerException: ${problem.name} $details';
}

/// Who is signed in on this device, and the keys that prove it.
final class Session {
  const Session({
    required this.userId,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  factory Session.decode(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return Session(
      userId: json['user_id'] as String,
      email: json['email'] as String,
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );
  }

  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  String encode() => jsonEncode({
    'user_id': userId,
    'email': email,
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toUtc().toIso8601String(),
  });
}

/// Calls the server's functions (`supabase/migrations`).
abstract interface class SyncServer {
  Future<Object?> call(String function, Map<String, Object?> arguments);
}

/// A Supabase project.
final class Supabase {
  Supabase({
    required this.url,
    required this.publicKey,
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  /// Without a slash at the end.
  final String url;

  /// This key only names the project. The access rules protect the data.
  final String publicKey;

  final DateTime Function() _now;
  final _client = HttpClient()..connectionTimeout = const Duration(seconds: 15);

  /// Signs in with the proof that Google gives an Android app.
  Future<Session> signInWithGoogle(String idToken) =>
      _session('id_token', {'provider': 'google', 'id_token': idToken});

  /// The page where the user signs in with a browser. It ends by opening
  /// [returnTo] with a `code`. [challenge] is the hash of a secret that only
  /// this app knows, so nobody else can use that code.
  Uri browserSignIn({required String returnTo, required String challenge}) =>
      Uri.parse('$url/auth/v1/authorize').replace(
        queryParameters: {
          'provider': 'google',
          'redirect_to': returnTo,
          'code_challenge': challenge,
          'code_challenge_method': 's256',
          // Lets the user choose between several Google accounts.
          'prompt': 'select_account',
        },
      );

  Future<Session> finishBrowserSignIn({
    required String code,
    required String secret,
  }) => _session('pkce', {'auth_code': code, 'code_verifier': secret});

  Future<Session> refresh(Session session) =>
      _session('refresh_token', {'refresh_token': session.refreshToken});

  /// Makes this device's keys useless.
  Future<void> signOut(Session session) => _post(
    '/auth/v1/logout?scope=local',
    const {},
    token: session.accessToken,
  );

  Future<Object?> callFunction(
    Session session,
    String function,
    Map<String, Object?> arguments,
  ) => _post('/rest/v1/rpc/$function', arguments, token: session.accessToken);

  Future<Session> _session(String grant, Map<String, Object?> body) async {
    final answer = await _post('/auth/v1/token?grant_type=$grant', body);
    try {
      final json = answer! as Map<String, dynamic>;
      final user = json['user'] as Map<String, dynamic>;
      return Session(
        userId: user['id'] as String,
        email: user['email'] as String? ?? '',
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
        expiresAt: _now().add(Duration(seconds: json['expires_in'] as int)),
      );
    } on TypeError {
      throw const ServerException(ServerProblem.unreachable, 'Wrong answer');
    }
  }

  Future<Object?> _post(
    String path,
    Map<String, Object?> body, {
    String? token,
  }) async {
    final int status;
    final String text;
    try {
      (status, text) = await _send(
        Uri.parse('$url$path'),
        body,
        token,
      ).timeout(const Duration(seconds: 90));
    } on IOException catch (error) {
      throw ServerException(ServerProblem.unreachable, '$error');
    } on TimeoutException {
      throw const ServerException(ServerProblem.unreachable, 'No answer');
    } on FormatException {
      throw const ServerException(ServerProblem.unreachable, 'Wrong answer');
    }

    Object? answer;
    var isJson = text.isEmpty;
    try {
      if (text.isNotEmpty) answer = jsonDecode(text);
      isJson = true;
    } on FormatException {
      // For example, the sign-in page of a public network.
    }
    if (status >= 200 && status < 300 && isJson) return answer;

    final message = switch (answer) {
      {'message': final String message} => message,
      {'msg': final String message} => message,
      {'error_description': final String message} => message,
      _ => 'Status $status',
    };
    throw ServerException(_problemOf(status, message, path, isJson), message);
  }

  Future<(int, String)> _send(
    Uri uri,
    Map<String, Object?> body,
    String? token,
  ) async {
    final request = await _client.postUrl(uri);
    request.headers
      ..contentType = ContentType.json
      ..set('apikey', publicKey);
    if (token != null) request.headers.set('Authorization', 'Bearer $token');
    request.add(utf8.encode(jsonEncode(body)));
    final response = await request.close();
    return (response.statusCode, await utf8.decodeStream(response));
  }

  static ServerProblem _problemOf(
    int status,
    String message,
    String path,
    bool isJson,
  ) {
    if (message == 'not_a_member') return ServerProblem.notInvited;
    if (message == 'app_too_old') return ServerProblem.appTooOld;
    if (message == 'not_signed_in') return ServerProblem.signedOut;
    if (!isJson || status == 429 || status >= 500) {
      return ServerProblem.unreachable;
    }
    final isSignIn = path.startsWith('/auth/');
    if (status == 401 || status == 403 || isSignIn) {
      return ServerProblem.signedOut;
    }
    return ServerProblem.broken;
  }
}

/// Calls the server as the signed-in user, and keeps the session fresh.
final class SignedInServer implements SyncServer {
  SignedInServer(
    this._project,
    this._session, {
    required this.onRenewed,
    this.reload,
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  final Supabase _project;
  final DateTime Function() _now;

  /// Must store the session: the previous one no longer works.
  final Future<void> Function(Session session) onRenewed;

  /// Reads the session that is stored. Another part of the app, such as a
  /// background job, may have renewed it since. Renewing again with the old key
  /// would then fail and sign the user out.
  final Future<Session?> Function()? reload;

  Session _session;
  Session get session => _session;
  Future<void>? _renewing;

  @override
  Future<Object?> call(String function, Map<String, Object?> arguments) async {
    if (!_session.expiresAt.isAfter(_now().add(const Duration(minutes: 1)))) {
      await _renew();
    }
    final used = _session;
    try {
      return await _project.callFunction(used, function, arguments);
    } on ServerException catch (error) {
      if (error.problem != ServerProblem.signedOut) rethrow;
      // The device's clock may be wrong, so this is tried once.
      if (identical(used, _session)) await _renew();
      return _project.callFunction(_session, function, arguments);
    }
  }

  /// Takes the stored session if it is another one of the same user. Returns
  /// whether that session can be used now, without renewing.
  Future<bool> _adoptStored() async {
    Session? stored;
    try {
      stored = await reload?.call();
    } catch (_) {
      return false; // Unreadable. Renewing is then the best that can be done.
    }
    if (stored == null ||
        stored.userId != _session.userId ||
        stored.refreshToken == _session.refreshToken) {
      return false;
    }
    _session = stored;
    return stored.expiresAt.isAfter(_now().add(const Duration(minutes: 1)));
  }

  /// Two calls at once share one renewal.
  Future<void> _renew() => _renewing ??= () async {
    try {
      if (await _adoptStored()) return;
      _session = await _project.refresh(_session);
      await onRenewed(_session);
    } finally {
      _renewing = null;
    }
  }();
}
