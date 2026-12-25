import 'package:flutter/services.dart';

const _channel = MethodChannel('com.akashdealwis.divide/lock');

/// Whether the phone has a fingerprint, PIN or other screen lock to ask for.
/// See `PhoneLock.kt`.
Future<bool> phoneHasLock() async {
  try {
    return await _channel.invokeMethod<bool>('available') ?? false;
  } on MissingPluginException {
    return false;
  }
}

/// Shows Android's own question for the fingerprint or PIN, with [title].
/// DIVIDE never sees either; it only hears whether it was right.
Future<bool> askPhoneLock(String title) async {
  try {
    return await _channel.invokeMethod<bool>('ask', title) ?? false;
  } on PlatformException {
    return false;
  }
}

/// Hides what the app shows from the list of recent apps.
Future<void> hideInRecents(bool hide) async {
  try {
    await _channel.invokeMethod<void>('hideInRecents', hide);
  } on MissingPluginException {
    // Not on Android, such as in tests.
  }
}
