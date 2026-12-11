import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

import 'account.dart';
import 'server_config.dart';

/// The user did not finish, or Google refused this app.
final class SignInStopped implements Exception {
  const SignInStopped([this.details = '']);

  final String details;
}

abstract interface class GoogleSignInWay {
  /// Throws [SignInStopped] or [ServerException].
  Future<Session> signIn();

  /// Ends a [signIn] that is waiting for the user.
  void cancel();
}

final googleSignInWayProvider = Provider<GoogleSignInWay>(
  (ref) => throw StateError('Not set'),
);

/// Android's own window with the accounts of the phone.
final class AndroidSignIn implements GoogleSignInWay {
  AndroidSignIn(this._project);

  final Supabase _project;
  Future<void>? _ready;

  @override
  Future<Session> signIn() async {
    final google = GoogleSignIn.instance;
    final String? proof;
    try {
      await (_ready ??= google.initialize(serverClientId: googleWebClientId));
      // Otherwise the account used before is taken without asking.
      await google.signOut();
      proof = (await google.authenticate()).authentication.idToken;
    } on GoogleSignInException catch (error) {
      throw SignInStopped('${error.code.name} ${error.description ?? ''}');
    }
    if (proof == null) throw const SignInStopped('no token');
    return _project.signInWithGoogle(proof);
  }

  @override
  void cancel() {}
}

/// The system's browser. It returns to a page that this app serves meanwhile.
final class BrowserSignIn implements GoogleSignInWay {
  BrowserSignIn(this._project, {Future<bool> Function(Uri page)? open})
    : _openPage =
          open ??
          ((page) => launchUrl(page, mode: LaunchMode.externalApplication));

  final Supabase _project;
  final Future<bool> Function(Uri page) _openPage;
  Completer<String>? _waiting;

  @override
  Future<Session> signIn() async {
    cancel();
    final waiting = _waiting = Completer<String>();
    final servers = await _listen(waiting);
    try {
      final random = Random.secure();
      final secret = base64UrlEncode([
        for (var i = 0; i < 48; i++) random.nextInt(256),
      ]);
      final challenge = base64UrlEncode(
        sha256.convert(ascii.encode(secret)).bytes,
      ).replaceAll('=', '');
      final isOpen = await _openPage(
        _project.browserSignIn(
          returnTo: browserReturnUrl,
          challenge: challenge,
        ),
      );
      if (!isOpen) throw const SignInStopped('no browser');
      final code = await waiting.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () => throw const SignInStopped('too late'),
      );
      return await _project.finishBrowserSignIn(code: code, secret: secret);
    } finally {
      for (final server in servers) {
        // Lets the last page reach the browser.
        unawaited(server.close());
      }
      if (identical(_waiting, waiting)) _waiting = null;
    }
  }

  @override
  void cancel() {
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null && !waiting.isCompleted) {
      waiting.completeError(const SignInStopped());
    }
  }

  Future<List<HttpServer>> _listen(Completer<String> waiting) async {
    final servers = <HttpServer>[];
    // A browser may use either address for "localhost". Neither can be reached
    // from another device.
    for (final address in [
      InternetAddress.loopbackIPv4,
      InternetAddress.loopbackIPv6,
    ]) {
      try {
        final server = await HttpServer.bind(address, browserReturnPort);
        server.listen((request) => _answer(request, waiting));
        servers.add(server);
      } on SocketException catch (error) {
        if (address == InternetAddress.loopbackIPv4) {
          throw SignInStopped('port: ${error.message}');
        }
      }
    }
    return servers;
  }

  Future<void> _answer(HttpRequest request, Completer<String> waiting) async {
    final values = request.uri.queryParameters;
    final code = values['code'];
    final error = values['error_description'] ?? values['error'];
    if (code == null && error == null) {
      // Such as the page's icon.
      request.response.statusCode = HttpStatus.notFound;
      return request.response.close();
    }
    request.response
      ..headers.contentType = ContentType.html
      ..write(
        '<!doctype html><meta charset="utf-8"><title>Dwaneeq</title>'
        '<body style="font:20px sans-serif;text-align:center;margin-top:20vh">'
        '${code != null ? 'تم. ارجع إلى دوانيق.<br>Done. Return to Dwaneeq.' : 'لم يتم تسجيل الدخول. ارجع إلى دوانيق.<br>'
                  'You are not signed in. Return to Dwaneeq.'}',
      );
    await request.response.close();
    if (waiting.isCompleted) return;
    code != null
        ? waiting.complete(code)
        : waiting.completeError(SignInStopped(error!));
  }
}

/// Android's key store, or Windows' protection for the signed-in user.
final class SystemVault implements Vault {
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String name) => _storage.read(key: name);

  @override
  Future<void> write(String name, String value) =>
      _storage.write(key: name, value: value);

  @override
  Future<void> delete(String name) => _storage.delete(key: name);
}
