import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The same as in `pubspec.yaml`. A test checks it.
const appVersion = '1.0.0';

const _releases =
    'https://api.github.com/repos/Ziad-Ashraf-Mostafa/dwaneeq-app/releases/latest';

/// Only this site is opened for an update.
const releasesPage =
    'https://github.com/Ziad-Ashraf-Mostafa/dwaneeq-app/releases/latest';

/// Gets the answer about the newest release. Null if it cannot be reached or
/// there is none.
final releaseSourceProvider = Provider<Future<String?> Function()>(
  (ref) => _download,
);

/// The newer version that can be installed, or null.
final updateProvider = FutureProvider<String?>((ref) async {
  final text = await ref.watch(releaseSourceProvider)();
  return text == null ? null : newerVersion(text);
});

Future<String?> _download() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    return await Future(() async {
      final request = await client.getUrl(Uri.parse(_releases));
      request.headers
        ..set('User-Agent', 'Dwaneeq')
        ..set('Accept', 'application/vnd.github+json');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) return null;
      return utf8.decodeStream(response);
    }).timeout(const Duration(seconds: 15));
  } on Exception {
    return null;
  } finally {
    client.close(force: true);
  }
}

/// Reads an answer such as `{"tag_name": "v1.2.0"}`.
String? newerVersion(String answer, {String current = appVersion}) {
  try {
    final tag = (jsonDecode(answer) as Map<String, dynamic>)['tag_name'];
    final match = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$').firstMatch(tag as String);
    if (match == null) return null;
    final found = [for (var i = 1; i <= 3; i++) int.parse(match[i]!)];
    final own = current.split('.').map(int.parse).toList();
    for (var i = 0; i < 3; i++) {
      if (found[i] != own[i]) return found[i] > own[i] ? found.join('.') : null;
    }
  } on FormatException {
    // Not an answer from GitHub.
  } on TypeError {
    // The same.
  }
  return null;
}
