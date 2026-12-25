import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:divide/app_version.dart';
import 'package:divide/update/app_updater.dart';
import 'package:divide/util/version.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

final update = AppUpdate(
  version: '9.0.0',
  changes: const ['Something better'],
  url: Uri.parse('https://example.com/divide.apk'),
  size: 50000000,
);

Map<String, Object?> release(String tag, {String body = ''}) => {
  'tag_name': tag,
  'body': body,
  'assets': [
    {'name': 'notes.txt', 'browser_download_url': 'https://x/n', 'size': 1},
    {'name': 'a.apk', 'browser_download_url': 'https://x/a.apk', 'size': 5},
  ],
};

void main() {
  setUpAll(loadFont);

  test('versions become build numbers', () {
    expect(buildNumber('0.2.1'), 201);
    expect(buildNumber('v1.10.3'), 11003);
    expect(buildNumber('1.2'), isNull);
    expect(buildNumber('1.100.0'), isNull);
  });

  group('reading a release', () {
    test('only a higher version is an update', () {
      expect(AppUpdate.fromRelease(release('v0.2.0'), current: '0.2.0'), null);
      expect(AppUpdate.fromRelease(release('v0.1.9'), current: '0.2.0'), null);
      final found = AppUpdate.fromRelease(
        release('v0.10.0', body: '- One\r\n\r\n* Two\r\n'),
        current: '0.9.0',
      )!;
      expect(found.version, '0.10.0');
      expect(found.changes, ['One', 'Two']);
      expect(found.url, Uri.parse('https://x/a.apk'));
      expect(found.size, 5);
    });

    test('an unexpected answer is reported', () {
      for (final json in [
        null,
        <String, Object?>{},
        release('nightly'),
        {...release('v9.0.0'), 'assets': <Object?>[]},
      ]) {
        expect(
          () => AppUpdate.fromRelease(json, current: '0.2.0'),
          throwsFormatException,
        );
      }
    });
  });

  group('downloading', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    late Directory cache;
    late HttpServer server;
    late int port;
    late FutureOr<void> Function(HttpRequest request) answer;

    setUp(() async {
      // The test binding blocks real connections; these go to this computer.
      HttpOverrides.global = null;
      cache = Directory.systemTemp.createTempSync('divide');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('com.akashdealwis.divide/update'),
            (call) async => cache.path,
          );
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      port = server.port;
      server.listen((request) => answer(request));
    });

    tearDown(() async {
      await server.close(force: true);
      cache.deleteSync(recursive: true);
    });

    AppUpdate local(int size) => AppUpdate(
      version: '9.0.0',
      changes: const [],
      url: Uri.parse('http://127.0.0.1:$port/a.apk'),
      size: size,
    );

    List<String> files() => [
      for (final file in Directory('${cache.path}/updates').listSync())
        file.uri.pathSegments.last,
    ];

    Future<File> download(int size, [DownloadHandle? handle]) =>
        AppUpdater().download(
          local(size),
          handle: handle ?? DownloadHandle(),
          onProgress: (_) {},
        );

    test('saves the file and reuses it', () async {
      var requests = 0;
      answer = (request) {
        requests++;
        request.response.add(utf8.encode('12345'));
        return request.response.close();
      };
      expect((await download(5)).readAsStringSync(), '12345');
      await download(5);
      expect(requests, 1);
    });

    test('a short or refused download leaves nothing behind', () async {
      answer = (request) {
        request.response.add(utf8.encode('123'));
        return request.response.close();
      };
      await expectLater(download(5), throwsA(isA<UpdateException>()));
      answer = (request) {
        request.response.statusCode = 404;
        return request.response.close();
      };
      await expectLater(download(5), throwsA(isA<UpdateException>()));
      expect(files(), isEmpty);
    });

    test('cancelling or losing the server is reported', () async {
      final handle = DownloadHandle();
      answer = (request) async {
        request.response.contentLength = 5;
        request.response.add(utf8.encode('1'));
        await request.response.flush();
        handle.cancel();
      };
      await expectLater(download(5, handle), throwsA(isA<UpdateException>()));
      await server.close(force: true);
      await expectLater(download(5), throwsA(isA<UpdateException>()));
      expect(files(), isEmpty);
    });

    test('clean-up keeps only a newer finished download', () async {
      final folder = Directory('${cache.path}/updates')..createSync();
      for (final name in ['$appVersion.apk', '9.0.0.apk', '9.0.1.apk.part']) {
        File('${folder.path}/$name').writeAsStringSync('x');
      }
      await AppUpdater().cleanUp();
      expect(files(), ['9.0.0.apk']);
    });

    test('the daily check runs only once a day', () async {
      final now = DateTime.now();
      final file = File('${cache.path}/last_update_check')
        ..writeAsStringSync('${now.year}-${now.month}-${now.day}');
      expect(await AppUpdater().checkOncePerDay(), isNull);
      await AppUpdater().forgetLastCheck();
      expect(file.existsSync(), isFalse);
    });
  });

  group('the update sheet', () {
    late FakeUpdater updater;
    setUp(() => updater = FakeUpdater()..daily = update);

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await startApp(tester, updater: updater);
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('appears on start and Later closes it', (tester) async {
      await open(tester);
      expect(find.text('Update to 9.0.0'), findsOneWidget);
      expect(find.text('Something better'), findsOneWidget);
      await tap(tester, 'Later');
      expect(find.text('Update to 9.0.0'), findsNothing);
    });

    testWidgets('explains the permission, downloads and installs', (
      tester,
    ) async {
      updater.allowed = false;
      await open(tester);
      await tap(tester, 'Update');
      expect(find.textContaining('needs your permission'), findsOneWidget);
      updater.allowWhenAsked = false;
      await tap(tester, 'Open settings');
      expect(find.textContaining('needs your permission'), findsOneWidget);
      updater.allowWhenAsked = true;
      await tap(tester, 'Open settings');
      updater.progress!(20000000);
      await tester.pumpAndSettle();
      expect(find.textContaining('20 of 50 MB'), findsOneWidget);
      updater.downloading.complete(File('a.apk'));
      await tester.pumpAndSettle();
      expect(updater.installs, 1);

      // Coming back to the app means the install was cancelled.
      updater.installing.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('was not installed'), findsOneWidget);
      updater.installing = Completer();
      await tap(tester, 'Install');
      expect(updater.installs, 2);
    });

    testWidgets('a failed download can be tried again', (tester) async {
      await open(tester);
      await tap(tester, 'Update');
      updater.downloading.completeError(const UpdateException('No internet'));
      await tester.pumpAndSettle();
      expect(find.text('No internet'), findsOneWidget);
      updater.downloading = Completer();
      await tap(tester, 'Try again');
      expect(find.textContaining('Downloading'), findsOneWidget);
    });

    testWidgets('Cancel stops the download', (tester) async {
      await open(tester);
      await tap(tester, 'Update');
      await tap(tester, 'Cancel');
      expect(updater.handle!.cancelled, isTrue);
      updater.downloading.complete(File('a.apk'));
      await tester.pumpAndSettle();
      expect(updater.installs, 0);
    });

    testWidgets('Settings reports the result of a check', (tester) async {
      updater.daily = null;
      await open(tester);
      await tester.tap(find.bySemanticsLabel('Settings').last);
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(
        tester.element(find.text('Check for updates')),
        alignment: 0.3,
      );
      await tester.pumpAndSettle();
      await tap(tester, 'Check for updates');
      expect(find.text('You have the newest version.'), findsOneWidget);
      updater.checkProblem = const UpdateException('No internet');
      await tap(tester, 'Check for updates');
      expect(find.text('No internet'), findsOneWidget);
      updater
        ..checkProblem = null
        ..latest = update;
      await tap(tester, 'Check for updates');
      expect(find.text('Update to 9.0.0'), findsOneWidget);
    });
  });
}
