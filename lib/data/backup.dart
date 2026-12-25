import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

import 'app_database.dart';

/// What is inside a backup file.
typedef Backup = ({SavedData data, DateTime made});

/// A file that cannot be restored, explained in words for the owner.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Marks a file as a backup of this app: "DIVD" in the place SQLite keeps for
/// such a mark.
const _mark = 0x44495644;
const _markOffset = 68;
const _versionOffset = 60;
const _headerSize = 100;

/// When the backup was made. Only backup files have this setting.
const _made = 'backupMade';

/// A backup is a copy of the database, so an old one goes through the same
/// migrations as an old app.
Future<Uint8List> writeBackup(AppDatabase db, DateTime now) =>
    _withFile((file) async {
      await db.customStatement('VACUUM INTO ?', [file.path]);
      final copy = _open(file);
      try {
        await copy.saveSetting(_made, now.toIso8601String());
        await copy.customStatement('PRAGMA application_id = $_mark');
      } finally {
        await copy.close();
      }
      return file.readAsBytes();
    });

/// Reads and checks a backup without changing anything saved. Throws a
/// [BackupException] when the file is not a whole backup.
Future<Backup> readBackup(Uint8List bytes) {
  if (bytes.length < _headerSize) throw _notABackup;
  final header = ByteData.sublistView(bytes, 0, _headerSize);
  if (header.getUint32(_markOffset) != _mark) throw _notABackup;
  return _withFile((file) async {
    await file.writeAsBytes(bytes);
    final db = _open(file);
    try {
      if (header.getUint32(_versionOffset) > db.schemaVersion) {
        throw const BackupException(
          'This backup is from a newer DIVIDE. Update the app, then try again.',
        );
      }
      final problems = await db.customSelect('PRAGMA integrity_check').get();
      final lost = await db.customSelect('PRAGMA foreign_key_check').get();
      if (problems.single.data.values.single != 'ok' || lost.isNotEmpty) {
        throw _damaged;
      }
      final data = await db.readAll();
      final made = DateTime.parse(data.settings.remove(_made)!);
      return (data: data, made: made);
    } on BackupException {
      rethrow;
    } on Object {
      // Broken files fail in many ways, and all mean the same to the owner.
      throw _damaged;
    } finally {
      await db.close();
    }
  });
}

const _notABackup = BackupException(
  'This file is not a DIVIDE backup. Choose a file that ends with .divide.',
);
const _damaged = BackupException(
  'This backup is damaged and cannot be used. Nothing has changed.',
);

AppDatabase _open(File file) {
  // Only warns about two of the same file, which this never is.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase(file));
}

/// Lends a file of the phone's temporary folder to [use], then removes it.
Future<T> _withFile<T>(Future<T> Function(File file) use) async {
  final folder = await Directory.systemTemp.createTemp('backup');
  try {
    return await use(File('${folder.path}/backup.sqlite'));
  } finally {
    await folder.delete(recursive: true);
  }
}
