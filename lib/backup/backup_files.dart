import 'package:flutter/services.dart';

const _channel = MethodChannel('com.akashdealwis.divide/backup');

/// Lets the owner choose a place, such as Google Drive, and saves [bytes] there
/// as [name]. Returns false when nothing was chosen. See `BackupFiles.kt`.
Future<bool> saveBackupFile(String name, Uint8List bytes) async =>
    await _channel.invokeMethod<bool>('save', {'name': name, 'bytes': bytes}) ??
    false;

/// Lets the owner choose a file. Returns null when nothing was chosen.
Future<Uint8List?> openBackupFile() => _channel.invokeMethod<Uint8List>('open');
