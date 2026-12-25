import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../app_version.dart';
import '../util/version.dart';

/// A published version that is newer than the installed one.
class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.changes,
    required this.url,
    required this.size,
  });

  final String version;
  final List<String> changes;
  final Uri url;

  /// Size of the APK in bytes.
  final int size;

  /// Reads GitHub's answer. Returns null when it is not newer than [current].
  static AppUpdate? fromRelease(Object? json, {required String current}) {
    if (json case {
      'tag_name': final String tag,
      'assets': final List<Object?> assets,
    }) {
      final latest = buildNumber(tag);
      if (latest == null) throw const FormatException('Unknown version');
      if (latest <= buildNumber(current)!) return null;
      for (final asset in assets) {
        if (asset
            case {
              'name': final String name,
              'browser_download_url': final String url,
              'size': final int size,
            }
            when name.endsWith('.apk')) {
          return AppUpdate(
            version: tag.replaceFirst('v', ''),
            changes: _changes(json['body']),
            url: Uri.parse(url),
            size: size,
          );
        }
      }
    }
    throw const FormatException('Release without an APK');
  }

  static List<String> _changes(Object? body) => [
    if (body is String)
      for (final line in const LineSplitter().convert(body))
        if (line.replaceFirst(RegExp(r'^\s*[-*]\s+'), '').trim() case final text
            when text.isNotEmpty)
          text,
  ];
}

/// A problem described in words the owner can act on.
class UpdateException implements Exception {
  const UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Lets a running download be stopped.
class DownloadHandle {
  HttpClient? _client;
  bool _cancelled = false;

  bool get cancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _client?.close(force: true);
  }
}

/// Finds, downloads and installs new versions from GitHub Releases.
class AppUpdater {
  static final latestRelease = Uri.https(
    'api.github.com',
    '/repos/akash-de-alwis/divide/releases/latest',
  );
  static const _channel = MethodChannel('com.akashdealwis.divide/update');
  static const _connectTimeout = Duration(seconds: 15);
  static const _stallTimeout = Duration(seconds: 30);

  late final Future<Directory> _cache = _channel
      .invokeMethod<String>('cacheDir')
      .then((path) => Directory(path!));

  Future<File> get _lastCheckFile async =>
      File('${(await _cache).path}/last_update_check');

  Future<Directory> get _downloads async =>
      Directory('${(await _cache).path}/updates');

  /// The daily check. Problems are ignored, because the owner did not ask for
  /// it; a check that failed is tried again the next time the app opens.
  Future<AppUpdate?> checkOncePerDay() async {
    try {
      final file = await _lastCheckFile;
      final today = _day(DateTime.now());
      if (file.existsSync() && file.readAsStringSync() == today) return null;
      return await check();
    } on Exception {
      return null;
    }
  }

  /// Returns the newer version, or null when this one is the newest.
  Future<AppUpdate?> check() => _explainProblems(() async {
    final client = HttpClient()..connectionTimeout = _connectTimeout;
    try {
      final update = await _fetchLatest(client).timeout(_stallTimeout);
      final file = await _lastCheckFile;
      file.writeAsStringSync(_day(DateTime.now()));
      return update;
    } finally {
      client.close(force: true);
    }
  });

  Future<AppUpdate?> _fetchLatest(HttpClient client) async {
    final request = await client.getUrl(latestRelease);
    request.headers
      ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
      ..set(HttpHeaders.userAgentHeader, 'divide-app');
    final response = await request.close();
    _checkStatus(response);
    final body = await utf8.decodeStream(response);
    return AppUpdate.fromRelease(jsonDecode(body), current: appVersion);
  }

  /// Makes the next opening of the app check again, even on the same day.
  Future<void> forgetLastCheck() async {
    try {
      (await _lastCheckFile).deleteSync();
    } on Exception {
      // Nothing was remembered.
    }
  }

  /// Removes APKs that are already installed and unfinished downloads.
  Future<void> cleanUp() async {
    try {
      final folder = await _downloads;
      if (!folder.existsSync()) return;
      for (final file in folder.listSync()) {
        final name = file.uri.pathSegments.last;
        final version = RegExp(r'^(.+)\.apk$').firstMatch(name)?.group(1);
        final number = version == null ? null : buildNumber(version);
        if (number == null || number <= buildNumber(appVersion)!) {
          file.deleteSync();
        }
      }
    } on Exception {
      // Leftover files are harmless; Android also clears this folder.
    }
  }

  /// Downloads the APK, or reuses it when it is already complete.
  Future<File> download(
    AppUpdate update, {
    required DownloadHandle handle,
    required void Function(int received) onProgress,
  }) => _explainProblems(() async {
    final folder = await _downloads;
    folder.createSync(recursive: true);
    final apk = File('${folder.path}/${update.version}.apk');
    if (apk.existsSync() && apk.lengthSync() == update.size) return apk;

    // Only a complete file gets the final name.
    final part = File('${apk.path}.part');
    final client = HttpClient()..connectionTimeout = _connectTimeout;
    handle._client = client;
    if (handle.cancelled) throw const UpdateException('Download cancelled.');
    try {
      final request = await client.getUrl(update.url).timeout(_stallTimeout);
      request.headers.set(HttpHeaders.userAgentHeader, 'divide-app');
      final response = await request.close().timeout(_stallTimeout);
      _checkStatus(response);
      final output = part.openSync(mode: FileMode.write);
      var received = 0;
      try {
        await for (final chunk in response.timeout(_stallTimeout)) {
          await output.writeFrom(chunk);
          received += chunk.length;
          onProgress(received);
        }
      } finally {
        output.closeSync();
      }
      if (received != update.size) {
        throw const HttpException('Incomplete download');
      }
      return part.renameSync(apk.path);
    } catch (_) {
      if (part.existsSync()) part.deleteSync();
      rethrow;
    } finally {
      client.close(force: true);
    }
  });

  /// Whether Android lets this app open the installer.
  Future<bool> canInstall() => _explainProblems(
    () async => await _channel.invokeMethod<bool>('canInstall') ?? false,
  );

  /// Opens the "allow installs" page and returns the choice afterwards.
  Future<bool> askToAllowInstalls() => _explainProblems(() async {
    // Some phones restart the app when the switch is turned on. Forgetting the
    // last check makes the update appear again if that happens.
    await forgetLastCheck();
    final allowed = await _channel.invokeMethod<bool>('askToAllowInstalls');
    (await _lastCheckFile).writeAsStringSync(_day(DateTime.now()));
    return allowed ?? false;
  });

  /// Opens the Android installer. Completes when it closes without installing;
  /// after a successful install Android has already stopped this version.
  Future<void> install(File apk) =>
      _explainProblems(() => _channel.invokeMethod<void>('install', apk.path));

  static String _day(DateTime time) => '${time.year}-${time.month}-${time.day}';

  static void _checkStatus(HttpClientResponse response) {
    switch (response.statusCode) {
      case HttpStatus.ok:
        return;
      case HttpStatus.forbidden || HttpStatus.tooManyRequests:
        throw const UpdateException(
          'GitHub is busy right now. Please try again in an hour.',
        );
      default:
        throw const UpdateException(
          'The update could not be reached. Please try again later.',
        );
    }
  }

  static Future<T> _explainProblems<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UpdateException {
      rethrow;
    } on FileSystemException {
      throw const UpdateException(
        'The update could not be saved. Your phone may be out of space.',
      );
    } on FormatException {
      throw const UpdateException(
        'The update could not be read. Please try again later.',
      );
    } on PlatformException {
      throw const UpdateException(
        'Your phone did not open the screen needed for the update.',
      );
    } on MissingPluginException {
      throw const UpdateException('Updates only work on an Android phone.');
    } on TimeoutException {
      throw const UpdateException(_offline);
    } on IOException {
      throw const UpdateException(_offline);
    }
  }

  static const _offline =
      'The connection did not work. Check your internet and try again.';
}
