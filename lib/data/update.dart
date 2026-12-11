import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

/// The same as in `pubspec.yaml`. A test checks it.
const appVersion = '2.0.0';

const _repo = 'zashraf-io/Dwaneeq-app';

const _releases = 'https://api.github.com/repos/$_repo/releases/latest';

/// Only this site is opened for an update.
const releasesPage = 'https://github.com/$_repo/releases/latest';

/// The file in each release with the SHA-256 of its other files.
const sumsName = 'SHA256SUMS';

/// Gets the answer about the newest release. Null if it cannot be reached or
/// there is none.
final releaseSourceProvider = Provider<Future<String?> Function()>(
  (ref) => _download,
);

/// Installs a downloaded update on this device. Null where the app cannot
/// install itself, so only the download page is offered.
final updateInstallerProvider = Provider<UpdateInstaller?>((ref) => null);

/// Downloads the files of an update.
final updateFetchProvider = Provider<Fetch>((ref) => fetchFromGitHub);

/// The folder for the downloaded update.
final updateFolderProvider = Provider<Future<Directory> Function()>(
  (ref) =>
      () async =>
          Directory(p.join(Directory.systemTemp.path, 'dwaneeq-update')),
);

/// The newer release, or null.
final updateProvider = FutureProvider<Release?>((ref) async {
  final text = await ref.watch(releaseSourceProvider)();
  final installer = ref.watch(updateInstallerProvider);
  return text == null
      ? null
      : newerRelease(text, fileEnding: installer?.fileEnding);
});

/// A file of a release.
class ReleaseFile {
  const ReleaseFile({
    required this.name,
    required this.url,
    required this.size,
  });

  final String name;
  final Uri url;
  final int size;
}

class Release {
  const Release(this.version, {this.file, this.sums});

  final String version;

  /// The file that installs it on this device, with the file of its sums.
  /// Null if the release has none, or the app cannot install itself here.
  final ReleaseFile? file;
  final ReleaseFile? sums;

  bool get canInstall => file != null && sums != null;
}

/// Reads an answer such as `{"tag_name": "v1.2.0", "assets": [...]}`. Returns
/// the release only if it is newer than [current]. Its file is the one whose
/// name ends with [fileEnding], such as `.apk`.
Release? newerRelease(
  String answer, {
  String current = appVersion,
  String? fileEnding,
}) {
  try {
    final release = jsonDecode(answer) as Map<String, dynamic>;
    final tag = release['tag_name'] as String;
    final match = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$').firstMatch(tag);
    if (match == null) return null;
    final found = [for (var i = 1; i <= 3; i++) int.parse(match[i]!)];
    final own = current.split('.').map(int.parse).toList();
    var isNewer = false;
    for (var i = 0; i < 3; i++) {
      if (found[i] != own[i]) {
        isNewer = found[i] > own[i];
        break;
      }
    }
    if (!isNewer) return null;
    final version = found.join('.');
    ReleaseFile? named(String name) {
      for (final asset in release['assets'] as List? ?? const []) {
        if (asset is! Map<String, dynamic> || asset['name'] != name) continue;
        final url = Uri.tryParse(asset['browser_download_url'] as String);
        final size = asset['size'];
        if (url == null || !isReleaseFile(url) || size is! int) return null;
        return ReleaseFile(name: name, url: url, size: size);
      }
      return null;
    }

    return Release(
      version,
      file: fileEnding == null ? null : named('Dwaneeq-$version$fileEnding'),
      sums: fileEnding == null ? null : named(sumsName),
    );
  } on FormatException {
    // Not an answer from GitHub.
  } on TypeError {
    // The same.
  }
  return null;
}

/// Whether [url] is a file of a release of this app on GitHub.
bool isReleaseFile(Uri url) =>
    url.scheme == 'https' &&
    url.host == 'github.com' &&
    !url.hasPort &&
    // GitHub's names ignore case.
    url.path.toLowerCase().startsWith(
      '/${_repo.toLowerCase()}/releases/download/',
    ) &&
    !url.pathSegments.contains('..');

/// GitHub sends release files from its own other sites.
bool _isGitHubSite(Uri url) =>
    url.scheme == 'https' &&
    !url.hasPort &&
    (url.host == 'github.com' || url.host.endsWith('.githubusercontent.com'));

/// The SHA-256 of [name] in a file such as `SHA256SUMS`, or null.
String? sumOf(String sums, String name) {
  for (final line in const LineSplitter().convert(sums)) {
    final match = RegExp(
      r'^([0-9a-fA-F]{64}) [ *]?(.+)$',
    ).firstMatch(line.trim());
    if (match != null && match[2]!.trim() == name) {
      return match[1]!.toLowerCase();
    }
  }
  return null;
}

/// Opens a file at [url] for reading.
typedef Fetch = Future<Stream<List<int>>> Function(Uri url);

class UpdateFailed implements Exception {
  const UpdateFailed(this.reason);

  final String reason;

  @override
  String toString() => 'Update failed: $reason';
}

/// Follows GitHub's redirects only to GitHub's sites, and only over HTTPS.
Future<Stream<List<int>>> fetchFromGitHub(Uri url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  var at = url;
  for (var hops = 0; hops < 5; hops++) {
    if (!_isGitHubSite(at)) throw UpdateFailed('Not GitHub: ${at.host}');
    final request = await client.getUrl(at);
    request
      ..followRedirects = false
      ..headers.set('User-Agent', 'Dwaneeq');
    final response = await request.close();
    if (response.isRedirect) {
      final location = response.headers.value(HttpHeaders.locationHeader);
      await response.drain<void>();
      if (location == null) break;
      at = at.resolve(location);
      continue;
    }
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      client.close(force: true);
      throw UpdateFailed('Answer ${response.statusCode}');
    }
    return response
        .timeout(const Duration(seconds: 30))
        .transform(
          StreamTransformer.fromHandlers(
            handleDone: (sink) {
              client.close();
              sink.close();
            },
          ),
        );
  }
  client.close(force: true);
  throw const UpdateFailed('Too many redirects');
}

/// Downloads the release's file into [folder], and checks its size and its
/// SHA-256 against the release's sums. [onProgress] gets 0 to 1.
Future<File> downloadUpdate(
  Release release,
  Directory folder, {
  required Fetch fetch,
  void Function(double done)? onProgress,
}) async {
  final file = release.file;
  final sums = release.sums;
  if (file == null || sums == null) {
    throw const UpdateFailed('Nothing to download');
  }
  if (sums.size > 100000) throw const UpdateFailed('Sums too long');
  final sumsText = await utf8.decodeStream(await fetch(sums.url));
  final expected = sumOf(sumsText, file.name);
  if (expected == null) throw const UpdateFailed('No sum for the file');

  if (folder.existsSync()) folder.deleteSync(recursive: true);
  folder.createSync(recursive: true);
  final target = File(p.join(folder.path, file.name));
  final out = target.openWrite();
  final hashed = _Hashed();
  final hasher = sha256.startChunkedConversion(hashed);
  var received = 0;
  try {
    await for (final chunk in await fetch(file.url)) {
      received += chunk.length;
      if (received > file.size) throw const UpdateFailed('File too long');
      hasher.add(chunk);
      out.add(chunk);
      onProgress?.call(received / file.size);
    }
  } finally {
    await out.close();
  }
  hasher.close();
  if (received != file.size) throw const UpdateFailed('File too short');
  if (hashed.value.toString() != expected) {
    target.deleteSync();
    throw const UpdateFailed('Wrong SHA-256');
  }
  return target;
}

class _Hashed implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}

/// What happened when an update was handed to the system.
enum InstallStart {
  /// The system installs it, after asking the user on Android.
  started,

  /// Android needs the user to allow Dwaneeq to install apps first.
  needsPermission,
}

abstract class UpdateInstaller {
  /// The end of the name of the file that installs the app here.
  String get fileEnding;

  /// Whether the user is asked before the download. On Windows the app
  /// closes to be updated; on Android the system asks after it.
  bool get asksFirst;

  Future<InstallStart> install(File file);
}

/// Runs the installer made by `windows/installer/dwaneeq.iss`, which closes
/// this app, installs the new version and opens it again.
class WindowsInstaller implements UpdateInstaller {
  @override
  String get fileEnding => '-setup.exe';

  @override
  bool get asksFirst => true;

  @override
  Future<InstallStart> install(File file) async {
    await Process.start(file.path, const [
      '/VERYSILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
      '/CLOSEAPPLICATIONS',
      '/relaunch=1',
    ], mode: ProcessStartMode.detached);
    exit(0);
  }
}

/// Hands the APK to Android's installer, in `MainActivity.kt`. Android shows
/// its own Install screen, and refuses an APK signed with another key.
class AndroidInstaller implements UpdateInstaller {
  static const _channel = MethodChannel('app.dwaneeq/update');

  @override
  String get fileEnding => '.apk';

  @override
  bool get asksFirst => false;

  @override
  Future<InstallStart> install(File file) async {
    final answer = await _channel.invokeMethod<String>('install', {
      'path': file.path,
    });
    return answer == 'permission'
        ? InstallStart.needsPermission
        : InstallStart.started;
  }
}

/// The state of downloading and installing an update.
sealed class UpdateRun {
  const UpdateRun();
}

class UpdateIdle extends UpdateRun {
  const UpdateIdle();
}

class UpdateDownloading extends UpdateRun {
  const UpdateDownloading(this.done);

  /// From 0 to 1.
  final double done;
}

class UpdateFailedRun extends UpdateRun {
  const UpdateFailedRun();
}

class UpdateNeedsPermission extends UpdateRun {
  const UpdateNeedsPermission();
}

class UpdateHandedOver extends UpdateRun {
  const UpdateHandedOver();
}

final updateRunProvider = NotifierProvider<UpdateRunner, UpdateRun>(
  UpdateRunner.new,
);

class UpdateRunner extends Notifier<UpdateRun> {
  @override
  UpdateRun build() => const UpdateIdle();

  bool get isBusy => state is UpdateDownloading;

  Future<void> run(Release release) async {
    final installer = ref.read(updateInstallerProvider);
    if (isBusy || installer == null || !release.canInstall) return;
    state = const UpdateDownloading(0);
    var shown = 0.0;
    try {
      final file = await downloadUpdate(
        release,
        await ref.read(updateFolderProvider)(),
        fetch: ref.read(updateFetchProvider),
        onProgress: (done) {
          // Fewer rebuilds: every whole percent.
          if (done - shown >= 0.01 || done == 1) {
            shown = done;
            state = UpdateDownloading(done);
          }
        },
      );
      state = switch (await installer.install(file)) {
        InstallStart.started => const UpdateHandedOver(),
        InstallStart.needsPermission => const UpdateNeedsPermission(),
      };
    } on Exception {
      state = const UpdateFailedRun();
    }
  }
}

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
