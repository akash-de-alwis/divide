// Releases a new version of the app. Commit all other work first, then:
//
//   dart run tool/release.dart 0.3.0 "First change" "Second change"
//
// The changes are shown inside the app, so write them in simple language.
// --trailer=TEXT adds a last line to the commit message.
import 'dart:io';

import 'package:divide/util/version.dart';

const _pubspec = 'pubspec.yaml';
const _appVersion = 'lib/app_version.dart';
const _changelog = 'CHANGELOG.md';

Future<void> main(List<String> args) async {
  final trailers = [
    for (final arg in args)
      if (arg.startsWith('--trailer=')) arg.substring('--trailer='.length),
  ];
  final words = args.where((arg) => !arg.startsWith('--trailer=')).toList();
  if (words.length < 2 || words.any((word) => word.trim().isEmpty)) {
    _stop('Use: dart run tool/release.dart 0.3.0 "What changed" "And this"');
  }
  final version = words.first;
  final changes = words.skip(1);
  final tag = 'v$version';

  final build = buildNumber(version);
  if (build == null || version.startsWith('v')) {
    _stop('$version is not a version such as 0.3.0.');
  }
  final pubspec = File(_pubspec).readAsStringSync();
  final line = RegExp(r'^version: (\S+)\+(\d+)$', multiLine: true);
  final current = line.firstMatch(pubspec)!;
  if (build <= int.parse(current.group(2)!)) {
    _stop('$version is not newer than ${current.group(1)}.');
  }

  if (_read('git', ['branch', '--show-current']) != 'main') {
    _stop('Switch to the main branch first.');
  }
  if (_read('git', ['status', '--porcelain']).isNotEmpty) {
    _stop('Commit the other changes first.');
  }
  await _run('git', ['fetch', '--quiet', '--tags', 'origin']);
  if (_read('git', ['rev-list', 'HEAD..origin/main']).isNotEmpty) {
    _stop('GitHub has newer commits. Pull them first.');
  }
  if (_read('git', ['tag', '--list', tag]).isNotEmpty) {
    _stop('$tag already exists.');
  }

  File(
    _pubspec,
  ).writeAsStringSync(pubspec.replaceFirst(line, 'version: $version+$build'));
  File(_appVersion).writeAsStringSync(
    File(_appVersion)
        .readAsStringSync()
        .replaceFirst(RegExp("appVersion = '.*'"), "appVersion = '$version'"),
  );
  File(_changelog).writeAsStringSync(
    File(_changelog).readAsStringSync().replaceFirst(
      '\n## ',
      '\n## $version\n\n${changes.map((c) => '- $c\n').join()}\n## ',
    ),
  );

  try {
    await _run('flutter', ['analyze']);
    await _run('flutter', ['test']);
  } on ProcessException {
    await _run('git', ['restore', _pubspec, _appVersion, _changelog]);
    _stop('Nothing was released, because a check failed.');
  }

  await _run('git', ['add', _pubspec, _appVersion, _changelog]);
  await _run('git', [
    'commit', '--quiet', '-m', 'Release $version', //
    for (final trailer in trailers) ...['-m', trailer],
  ]);
  await _run('git', ['tag', tag]);
  await _run('git', ['push', '--atomic', 'origin', 'main', tag]);

  stdout.writeln('GitHub is building $version. This takes about 5 minutes.');
  final run = await _findRun(tag);
  await _run('gh', ['run', 'watch', run, '--exit-status', '--interval', '20']);
  await _run('gh', ['release', 'view', tag]);
  stdout.writeln('Released $version.');
}

Future<String> _findRun(String tag) async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(const Duration(seconds: 3));
    final id = _read('gh', [
      'run', 'list', '--workflow', 'release.yml', '--branch', tag, //
      '--limit', '1', '--json', 'databaseId', '--jq', '.[].databaseId',
    ]);
    if (id.isNotEmpty) return id;
  }
  _stop('$tag was pushed, but GitHub did not start building it.');
}

/// Runs a program and shows its output. Throws when it fails.
Future<void> _run(String program, List<String> args) async {
  final process = await Process.start(
    program,
    args,
    mode: ProcessStartMode.inheritStdio,
    // flutter is a .bat file on Windows; the others get their text untouched.
    runInShell: program == 'flutter',
  );
  final code = await process.exitCode;
  if (code != 0) throw ProcessException(program, args, 'It failed', code);
}

String _read(String program, List<String> args) {
  final result = Process.runSync(program, args);
  if (result.exitCode != 0) _stop('${result.stderr}');
  return '${result.stdout}'.trim();
}

Never _stop(String message) {
  stderr.writeln(message);
  exit(1);
}
